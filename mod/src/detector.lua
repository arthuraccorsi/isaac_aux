-- Detects the nearest supported pickup (collectible, trinket, or card/rune) to any active player.

local Detector = {}

local GOLDEN_TRINKET_FLAG = (TrinketType and TrinketType.TRINKET_GOLDEN_FLAG) or 32768

local function isCurseOfBlindActive()
    local level = Game():GetLevel()
    if not level then
        return false
    end
    return (level:GetCurses() & LevelCurse.CURSE_OF_BLIND) ~= 0
end

local function classifyPickup(entity, blindActive, showUnderBlind)
    local variant = entity.Variant
    local subType = entity.SubType
    if not subType or subType <= 0 then
        return nil
    end

    if variant == PickupVariant.PICKUP_COLLECTIBLE then
        if blindActive and not showUnderBlind then
            return nil
        end
        return {
            kind = "collectible",
            id = subType,
            isGolden = false,
            entity = entity,
        }
    elseif variant == PickupVariant.PICKUP_TRINKET then
        local isGolden = (subType & GOLDEN_TRINKET_FLAG) ~= 0
        local baseId = subType & (~GOLDEN_TRINKET_FLAG)
        if baseId <= 0 then
            return nil
        end
        return {
            kind = "trinket",
            id = baseId,
            isGolden = isGolden,
            entity = entity,
        }
    elseif variant == PickupVariant.PICKUP_TAROTCARD then
        return {
            kind = "card",
            id = subType,
            isGolden = false,
            entity = entity,
        }
    end

    return nil
end

function Detector.findNearestPickup(config)
    local game = Game()
    local numPlayers = game:GetNumPlayers()
    if numPlayers <= 0 then
        return nil
    end

    local pickups = Isaac.FindByType(EntityType.ENTITY_PICKUP)
    if #pickups == 0 then
        return nil
    end

    local blindActive = isCurseOfBlindActive()
    local maxDistSq = config.DETECT_RADIUS * config.DETECT_RADIUS
    local bestDistSq = maxDistSq
    local bestMatch = nil

    for _, entity in ipairs(pickups) do
        local info = classifyPickup(entity, blindActive, config.SHOW_UNDER_BLIND)
        if info then
            local pos = entity.Position
            for i = 0, numPlayers - 1 do
                local player = Isaac.GetPlayer(i)
                if player then
                    local distSq = pos:DistanceSquared(player.Position)
                    if distSq < bestDistSq then
                        bestDistSq = distSq
                        bestMatch = info
                    end
                end
            end
        end
    end

    return bestMatch
end

function Detector.findDiceRoom()
    local room = Game():GetRoom()
    if not room or room:GetType() ~= RoomType.ROOM_DICE then
        return nil
    end

    local floors = Isaac.FindByType(EntityType.ENTITY_EFFECT, EffectVariant.DICE_FLOOR)
    for _, entity in ipairs(floors) do
        local subType = entity.SubType or 0
        -- Repentance DICE_FLOOR SubType is 0-indexed (0..5 -> 1..6 pips)
        local pips = subType + 1
        if pips < 1 then
            pips = 1
        elseif pips > 6 then
            pips = 6
        end
        return {
            pips = pips,
            entity = entity,
        }
    end

    -- Fallback if inside ROOM_DICE even after floor effect is gone/used
    return {
        pips = nil,
        entity = nil,
    }
end

return Detector
