-- Looks up item/trinket/card descriptions and matches synergies against current player inventory.

local Items = require("data.items")
local Trinkets = require("data.trinkets")
local Cards = require("data.cards")
local Synergies = require("data.synergies")

local SynergyEngine = {}

local function anyPlayerHas(kind, id)
    local numPlayers = Game():GetNumPlayers()
    for i = 0, numPlayers - 1 do
        local player = Isaac.GetPlayer(i)
        if player then
            if kind == "c" and player:HasCollectible(id) then
                return true
            elseif kind == "t" and player:HasTrinket(id) then
                return true
            end
        end
    end
    return false
end

local function findActiveSynergies(lookupKey)
    local entries = Synergies[lookupKey]
    if not entries then
        return {}
    end

    local matches = {}
    local seen = {}
    for _, entry in ipairs(entries) do
        local dedupKey = entry.kind .. ":" .. tostring(entry.id)
        if not seen[dedupKey] and anyPlayerHas(entry.kind, entry.id) then
            seen[dedupKey] = true
            table.insert(matches, entry)
        end
    end
    return matches
end

function SynergyEngine.evaluate(pickup)
    if not pickup then
        return nil
    end

    if pickup.kind == "collectible" then
        local data = Items[pickup.id]
        if not data then
            return {
                kind = "collectible",
                id = pickup.id,
                name = "Collectible #" .. tostring(pickup.id),
                badge = "ITEM",
                quality = nil,
                effects = { "No local description found." },
                goldenEffect = nil,
                matches = {},
            }
        end
        return {
            kind = "collectible",
            id = pickup.id,
            name = data.name,
            badge = data.q ~= nil and ("Q" .. tostring(data.q)) or "ITEM",
            quality = data.q,
            effects = data.effects or {},
            goldenEffect = nil,
            matches = findActiveSynergies("c:" .. tostring(pickup.id)),
        }
    elseif pickup.kind == "trinket" then
        local data = Trinkets[pickup.id]
        if not data then
            return {
                kind = "trinket",
                id = pickup.id,
                name = "Trinket #" .. tostring(pickup.id),
                badge = pickup.isGolden and "GOLDEN TRINKET" or "TRINKET",
                isGolden = pickup.isGolden,
                effects = { "No local description found." },
                goldenEffect = nil,
                matches = {},
            }
        end
        return {
            kind = "trinket",
            id = pickup.id,
            name = data.name,
            badge = pickup.isGolden and "GOLDEN TRINKET" or "TRINKET",
            isGolden = pickup.isGolden,
            effects = data.effects or {},
            goldenEffect = pickup.isGolden and data.golden or nil,
            matches = findActiveSynergies("t:" .. tostring(pickup.id)),
        }
    elseif pickup.kind == "card" then
        local data = Cards[pickup.id]
        if not data then
            return {
                kind = "card",
                id = pickup.id,
                name = "Card/Rune #" .. tostring(pickup.id),
                badge = "CARD",
                effects = { "No local description found." },
                goldenEffect = nil,
                matches = {},
            }
        end
        return {
            kind = "card",
            id = pickup.id,
            name = data.name,
            badge = string.upper(data.cat or "CARD"),
            category = data.cat,
            effects = data.effects or {},
            goldenEffect = nil,
            matches = {},
        }
    end

    return nil
end

return SynergyEngine
