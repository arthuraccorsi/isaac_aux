-- Isaac Aux: Native Binding of Isaac: Repentance item, synergy, TAB loadout & Dice Room helper mod.

local mod = RegisterMod("Isaac Aux", 1)

local Config = require("src.config")
local Detector = require("src.detector")
local SynergyEngine = require("src.synergy_engine")
local Inventory = require("src.inventory")
local Overlay = require("src.overlay")

local enabled = true
local toastText = nil
local toastFramesLeft = 0

local scrollOffset = 0
local lastPickupKey = nil
local lastEvalFrame = -999
local cachedEval = nil

local wasTabHeld = false
local tabSnapshot = nil
local lastTabEvalFrame = -999
local tabState = {
    leftScroll = 0,
    rightScroll = 0,
    showDiceTab = false,
}

local function makePickupKey(pickup)
    if not pickup then
        return nil
    end
    return pickup.kind .. ":" .. tostring(pickup.id) .. ":" .. tostring(pickup.isGolden)
end

local function isMapButtonPressed()
    local game = Game()
    local numPlayers = game:GetNumPlayers()
    for i = 0, numPlayers - 1 do
        local player = Isaac.GetPlayer(i)
        if player and Input.IsActionPressed(ButtonAction.ACTION_MAP, player.ControllerIndex) then
            return true
        end
    end
    return Input.IsButtonPressed(Config.TAB_OVERLAY_KEY, 0)
end

local function getTabOpacity()
    local opacity = Options and Options.MapOpacity
    if type(opacity) ~= "number" then
        return 1.0
    end
    if opacity < 0.0 then
        return 0.0
    elseif opacity > 1.0 then
        return 1.0
    end
    return opacity
end

local function handleGlobalToggle()
    if Input.IsButtonTriggered(Config.TOGGLE_KEY, 0) then
        enabled = not enabled
        toastText = enabled and "Isaac Aux: ON" or "Isaac Aux: OFF"
        toastFramesLeft = 90
    end
end

local function handleLiveScroll()
    if not cachedEval then
        return
    end
    local totalMatches = #(cachedEval.matches or {})
    local maxOffset = math.max(0, totalMatches - Config.MAX_VISIBLE_SYNERGIES)
    if maxOffset <= 0 then
        scrollOffset = 0
        return
    end

    if Input.IsButtonTriggered(Config.SCROLL_UP_KEY, 0) then
        scrollOffset = math.max(0, scrollOffset - 1)
    elseif Input.IsButtonTriggered(Config.SCROLL_DOWN_KEY, 0) then
        scrollOffset = math.min(maxOffset, scrollOffset + 1)
    end
end

local function handleTabInput()
    if not tabSnapshot then
        return
    end

    if Input.IsButtonTriggered(Config.TAB_RIGHT_MODE_KEY, 0) then
        tabState.showDiceTab = not tabState.showDiceTab
    end

    local maxLeft = math.max(0, #tabSnapshot.passives - Config.TAB_MAX_PASSIVES)
    tabState.leftScroll = math.min(tabState.leftScroll, maxLeft)
    if Input.IsButtonTriggered(Config.SCROLL_UP_KEY, 0) then
        tabState.leftScroll = math.max(0, tabState.leftScroll - 1)
    elseif Input.IsButtonTriggered(Config.SCROLL_DOWN_KEY, 0) then
        tabState.leftScroll = math.min(maxLeft, tabState.leftScroll + 1)
    end

    local maxRight = math.max(0, #tabSnapshot.buildSynergies - Config.TAB_MAX_SYNERGIES)
    tabState.rightScroll = math.min(tabState.rightScroll, maxRight)
    if Input.IsButtonTriggered(Config.TAB_RIGHT_SCROLL_UP, 0) then
        tabState.rightScroll = math.max(0, tabState.rightScroll - 1)
    elseif Input.IsButtonTriggered(Config.TAB_RIGHT_SCROLL_DOWN, 0) then
        tabState.rightScroll = math.min(maxRight, tabState.rightScroll + 1)
    end
end

function mod:OnRender()
    local game = Game()
    handleGlobalToggle()

    if toastFramesLeft > 0 then
        toastFramesLeft = toastFramesLeft - 1
        Overlay.renderToast(toastText, Config)
        if not enabled then
            return
        end
    end

    if not enabled or game:IsPaused() or not game:GetHUD():IsVisible() then
        wasTabHeld = false
        tabSnapshot = nil
        return
    end

    -- 1. TAB / Map overlay: full loadout, active build synergies, and Dice Room reference
    if Config.SHOW_ON_TAB and isMapButtonPressed() then
        local frame = game:GetFrameCount()
        if not wasTabHeld then
            wasTabHeld = true
            tabSnapshot = Inventory.snapshot()
            lastTabEvalFrame = frame
            tabState.leftScroll = 0
            tabState.rightScroll = 0
        elseif (frame - lastTabEvalFrame) >= Config.CACHE_REFRESH_FRAMES then
            tabSnapshot = Inventory.snapshot()
            lastTabEvalFrame = frame
        end

        handleTabInput()
        local opacity = getTabOpacity()
        if opacity > 0.01 then
            Overlay.renderTabOverlay(tabSnapshot, tabState, Config, opacity)
        end
        return
    elseif wasTabHeld then
        wasTabHeld = false
        tabSnapshot = nil
    end

    -- 2. Live gameplay: nearby pickup inspector
    handleLiveScroll()
    local pickup = Detector.findNearestPickup(Config)
    local pickupKey = makePickupKey(pickup)

    if pickupKey ~= nil then
        local frame = game:GetFrameCount()
        if pickupKey ~= lastPickupKey then
            lastPickupKey = pickupKey
            scrollOffset = 0
            cachedEval = SynergyEngine.evaluate(pickup)
            lastEvalFrame = frame
        elseif (frame - lastEvalFrame) >= Config.CACHE_REFRESH_FRAMES then
            cachedEval = SynergyEngine.evaluate(pickup)
            lastEvalFrame = frame
        end

        if cachedEval then
            Overlay.render(cachedEval, scrollOffset, Config)
            return
        end
    else
        lastPickupKey = nil
        cachedEval = nil
        scrollOffset = 0
    end

    -- 3. Automatic Dice Room 1-6 pip guide when inside a Dice Room
    if Config.SHOW_DICE_ROOM_GUIDE then
        local diceInfo = Detector.findDiceRoom()
        if diceInfo then
            Overlay.renderDiceRoom(diceInfo, Config)
        end
    end
end

function mod:OnNewRoom()
    lastPickupKey = nil
    cachedEval = nil
    scrollOffset = 0
end

mod:AddCallback(ModCallbacks.MC_POST_RENDER, mod.OnRender)
mod:AddCallback(ModCallbacks.MC_POST_NEW_ROOM, mod.OnNewRoom)
