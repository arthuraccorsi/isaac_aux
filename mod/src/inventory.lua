-- Builds a full snapshot of the player's current loadout and active build synergies (used on TAB overlay).

local Items = require("data.items")
local Trinkets = require("data.trinkets")
local Cards = require("data.cards")
local Synergies = require("data.synergies")

local Inventory = {}

local GOLDEN_TRINKET_FLAG = (TrinketType and TrinketType.TRINKET_GOLDEN_FLAG) or 32768

local PRIORITY = {
    anti = 0,
    override = 1,
    synergy = 2,
    note = 3,
}

local function firstEffect(list)
    if list and list[1] then
        return list[1]
    end
    return ""
end

function Inventory.snapshot()
    local game = Game()
    local numPlayers = game:GetNumPlayers()

    local actives = {}
    local activeIds = {}
    local cards = {}
    local trinkets = {}
    local heldTrinketIds = {}
    local passives = {}
    local ownedKeys = {} -- "c:<id>" or "t:<id>" -> true

    for pIdx = 0, numPlayers - 1 do
        local player = Isaac.GetPlayer(pIdx)
        if player then
            -- 1. Active items (Primary, Secondary/Schoolbag, Pocket)
            local slots = {
                { slot = ActiveSlot.SLOT_PRIMARY, label = "Active" },
                { slot = ActiveSlot.SLOT_SECONDARY, label = "Active 2" },
                { slot = ActiveSlot.SLOT_POCKET, label = "Pocket" },
            }
            for _, s in ipairs(slots) do
                if s.slot ~= nil then
                    local id = player:GetActiveItem(s.slot)
                    if id and id > 0 and not activeIds[id] then
                        activeIds[id] = true
                        ownedKeys["c:" .. tostring(id)] = true
                        local data = Items[id]
                        table.insert(actives, {
                            id = id,
                            slotLabel = s.label,
                            name = data and data.name or ("Active #" .. tostring(id)),
                            quality = data and data.q or nil,
                            effect = data and firstEffect(data.effects) or "",
                        })
                    end
                end
            end

            -- 2. Held Cards / Runes / Soul Stones (slots 0..3)
            for slot = 0, 3 do
                local cardId = player:GetCard(slot)
                if cardId and cardId > 0 then
                    local data = Cards[cardId]
                    table.insert(cards, {
                        id = cardId,
                        name = data and data.name or ("Card #" .. tostring(cardId)),
                        category = data and data.cat or "Card",
                        effect = data and firstEffect(data.effects) or "",
                    })
                end
            end

            -- 3. Held Trinkets (slots 0..1)
            for slot = 0, 1 do
                local rawTrinket = player:GetTrinket(slot)
                if rawTrinket and rawTrinket > 0 then
                    local isGolden = (rawTrinket & GOLDEN_TRINKET_FLAG) ~= 0
                    local baseId = rawTrinket & (~GOLDEN_TRINKET_FLAG)
                    if baseId > 0 and not heldTrinketIds[baseId] then
                        heldTrinketIds[baseId] = true
                        ownedKeys["t:" .. tostring(baseId)] = true
                        local data = Trinkets[baseId]
                        table.insert(trinkets, {
                            id = baseId,
                            name = data and data.name or ("Trinket #" .. tostring(baseId)),
                            isGolden = isGolden,
                            gulped = false,
                            effect = data and firstEffect(data.effects) or "",
                        })
                    end
                end
            end

            -- 4. Smelted / Gulped Trinkets
            for trinketId, data in pairs(Trinkets) do
                if not heldTrinketIds[trinketId] and player:HasTrinket(trinketId) then
                    heldTrinketIds[trinketId] = true
                    ownedKeys["t:" .. tostring(trinketId)] = true
                    table.insert(trinkets, {
                        id = trinketId,
                        name = data.name,
                        isGolden = false,
                        gulped = true,
                        effect = firstEffect(data.effects),
                    })
                end
            end

            -- 5. Passive Collectibles
            for itemId, data in pairs(Items) do
                if not activeIds[itemId] and not ownedKeys["c:" .. tostring(itemId)] and player:HasCollectible(itemId) then
                    ownedKeys["c:" .. tostring(itemId)] = true
                    table.insert(passives, {
                        id = itemId,
                        name = data.name,
                        quality = data.q,
                        effect = firstEffect(data.effects),
                    })
                end
            end
        end
    end

    -- Sort passives: highest quality first, then alphabetically
    table.sort(passives, function(a, b)
        local qa = a.quality or -1
        local qb = b.quality or -1
        if qa ~= qb then
            return qa > qb
        end
        return a.name < b.name
    end)

    -- 6. Active Synergies among all items/trinkets currently owned
    local buildSynergies = {}
    local seenPairs = {}

    for keyA, _ in pairs(ownedKeys) do
        local entries = Synergies[keyA]
        if entries then
            local kindA, idAStr = string.match(keyA, "^([ct]):(%d+)$")
            local idA = tonumber(idAStr)
            local nameA = kindA == "c" and (Items[idA] and Items[idA].name or keyA)
                or (Trinkets[idA] and Trinkets[idA].name or keyA)

            for _, entry in ipairs(entries) do
                local keyB = entry.kind .. ":" .. tostring(entry.id)
                if ownedKeys[keyB] then
                    local pairKey = keyA < keyB and (keyA .. "|" .. keyB) or (keyB .. "|" .. keyA)
                    if not seenPairs[pairKey] then
                        seenPairs[pairKey] = true
                        table.insert(buildSynergies, {
                            nameA = nameA,
                            nameB = entry.name,
                            type = entry.type,
                            text = entry.text,
                        })
                    end
                end
            end
        end
    end

    table.sort(buildSynergies, function(a, b)
        local pa = PRIORITY[a.type] or 9
        local pb = PRIORITY[b.type] or 9
        if pa ~= pb then
            return pa < pb
        end
        return (a.nameA .. a.nameB) < (b.nameA .. b.nameB)
    end)

    return {
        actives = actives,
        cards = cards,
        trinkets = trinkets,
        passives = passives,
        buildSynergies = buildSynergies,
    }
end

return Inventory
