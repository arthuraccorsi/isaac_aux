-- In-game HUD overlay renderer using Repentance's built-in Font API.

local DiceRooms = require("data.dice_rooms")

local Overlay = {}

local font = Font()
local fontLoaded = false

local COLOR_DEFS = {
    shadow = { r = 0, g = 0, b = 0, a = 0.85 },
    white = { r = 0.96, g = 0.96, b = 0.96, a = 1.0 },
    muted = { r = 0.72, g = 0.72, b = 0.72, a = 1.0 },
    gold = { r = 1.0, g = 0.84, b = 0.25, a = 1.0 },
    purple = { r = 0.78, g = 0.58, b = 1.0, a = 1.0 },
    blue = { r = 0.50, g = 0.84, b = 1.0, a = 1.0 },
    amber = { r = 1.0, g = 0.74, b = 0.35, a = 1.0 },
    green = { r = 0.42, g = 0.96, b = 0.48, a = 1.0 },
    yellow = { r = 1.0, g = 0.88, b = 0.32, a = 1.0 },
    red = { r = 1.0, g = 0.38, b = 0.38, a = 1.0 },
    cyan = { r = 0.45, g = 0.90, b = 1.0, a = 1.0 },
}

local QUALITY_COLOR_KEYS = {
    [4] = "gold",
    [3] = "purple",
    [2] = "blue",
    [1] = "white",
    [0] = "muted",
}

local SYNERGY_STYLE = {
    anti = { tag = "[ANTI] ", colorKey = "red" },
    override = { tag = "[OVERRIDE] ", colorKey = "yellow" },
    synergy = { tag = "[SYNERGY] ", colorKey = "green" },
    note = { tag = "[NOTE] ", colorKey = "cyan" },
}

local cachedAlpha = nil
local cachedPalette = nil

local function getPalette(alpha)
    local a = alpha or 1.0
    if a < 0.0 then
        a = 0.0
    elseif a > 1.0 then
        a = 1.0
    end
    if cachedAlpha == a and cachedPalette then
        return cachedPalette
    end
    local palette = {}
    for name, def in pairs(COLOR_DEFS) do
        palette[name] = KColor(def.r, def.g, def.b, def.a * a)
    end
    cachedAlpha = a
    cachedPalette = palette
    return palette
end

local function ensureFontLoaded()
    if fontLoaded then
        return
    end
    font:Load("font/pftempestasevencondensed.fnt")
    if not font:IsLoaded() then
        font:Load("font/terminus.fnt")
    end
    fontLoaded = true
end

local function wrapText(text, maxChars)
    if not text or #text <= maxChars then
        return { text or "" }
    end

    local lines = {}
    local current = ""
    for word in string.gmatch(text, "%S+") do
        if #current == 0 then
            current = word
        elseif #current + 1 + #word <= maxChars then
            current = current .. " " .. word
        else
            table.insert(lines, current)
            current = word
        end
    end
    if #current > 0 then
        table.insert(lines, current)
    end
    return lines
end

local function drawShadowedLine(text, x, y, scale, colorKey, alpha)
    local palette = getPalette(alpha)
    local color = palette[colorKey] or palette.white
    font:DrawStringScaledUTF8(text, x + 1, y + 1, scale, scale, palette.shadow, 0, false)
    font:DrawStringScaledUTF8(text, x, y, scale, scale, color, 0, false)
end

local function getTitleColorKey(info)
    if info.kind == "collectible" then
        if info.quality ~= nil and QUALITY_COLOR_KEYS[info.quality] then
            return QUALITY_COLOR_KEYS[info.quality]
        end
        return "white"
    elseif info.kind == "trinket" then
        return info.isGolden and "gold" or "amber"
    elseif info.kind == "card" then
        if info.category == "Rune" or info.category == "Soul Stone" then
            return "purple"
        end
        return "blue"
    end
    return "white"
end

local function getSafeHudMargins()
    local hudOffset = (Options and type(Options.HUDOffset) == "number") and Options.HUDOffset or 0
    local offsetX = math.floor(20 * hudOffset)
    local offsetY = math.floor(12 * hudOffset)

    local foundHudOn = Options and Options.FoundHUD and Options.FoundHUD ~= 0
    local leftSafeX = (foundHudOn and 58 or 12) + offsetX

    local extraHud = Options and Options.ExtraHUDStyle
    local extraHudOn = extraHud ~= nil and extraHud ~= 0 and extraHud ~= false
    local rightSafeMargin = (extraHudOn and 44 or 12) + offsetX

    return leftSafeX, offsetY, rightSafeMargin
end

function Overlay.renderToast(message, config)
    ensureFontLoaded()
    local leftSafeX, offsetY = getSafeHudMargins()
    local x = math.max(config.OVERLAY_X, leftSafeX)
    local y = config.OVERLAY_Y + offsetY
    drawShadowedLine(message, x, y, config.TEXT_SCALE, "gold")
end

function Overlay.render(info, scrollOffset, config)
    if not info then
        return
    end
    ensureFontLoaded()

    local leftSafeX, offsetY = getSafeHudMargins()
    local x = math.max(config.OVERLAY_X, leftSafeX)
    local y = config.OVERLAY_Y + offsetY
    local scale = config.TEXT_SCALE
    local lh = config.LINE_HEIGHT
    local maxChars = config.MAX_CHARS_PER_LINE

    -- 1. Header: Name + Badge
    local header = info.name .. " [" .. info.badge .. "]"
    drawShadowedLine(header, x, y, scale * 1.12, getTitleColorKey(info))
    y = y + lh + 3

    -- 2. Effects bullets
    for _, eff in ipairs(info.effects) do
        local wrapped = wrapText("- " .. eff, maxChars)
        for idx, line in ipairs(wrapped) do
            local prefix = idx == 1 and "" or "  "
            drawShadowedLine(prefix .. line, x, y, scale, "white")
            y = y + lh
        end
    end

    -- 3. Golden trinket bonus (if applicable)
    if info.goldenEffect and #info.goldenEffect > 0 then
        local wrapped = wrapText("* Golden: " .. info.goldenEffect, maxChars)
        for idx, line in ipairs(wrapped) do
            local prefix = idx == 1 and "" or "  "
            drawShadowedLine(prefix .. line, x, y, scale, "gold")
            y = y + lh
        end
    end

    -- 4. Active Synergies with player's current inventory
    local matches = info.matches or {}
    local total = #matches
    if total > 0 then
        y = y + 4
        local maxVis = config.MAX_VISIBLE_SYNERGIES
        local startIdx = math.max(1, math.min(scrollOffset + 1, math.max(1, total - maxVis + 1)))
        local endIdx = math.min(total, startIdx + maxVis - 1)

        local synHeader = "Interactions (" .. tostring(total) .. ")"
        if total > maxVis then
            synHeader = synHeader .. " [" .. tostring(startIdx) .. "-" .. tostring(endIdx) .. " | [ / ]]"
        end
        drawShadowedLine(synHeader, x, y, scale, "amber")
        y = y + lh + 1

        for i = startIdx, endIdx do
            local m = matches[i]
            local style = SYNERGY_STYLE[m.type] or SYNERGY_STYLE.note
            local lineText = style.tag .. m.name .. ": " .. m.text
            local wrapped = wrapText(lineText, maxChars)
            for idx, line in ipairs(wrapped) do
                local prefix = idx == 1 and "" or "  "
                drawShadowedLine(prefix .. line, x, y, scale, style.colorKey)
                y = y + lh
            end
        end
    end
end

local function truncate(text, maxLen)
    if not text or #text <= maxLen then
        return text or ""
    end
    return string.sub(text, 1, maxLen - 3) .. "..."
end

function Overlay.renderDiceRoom(diceInfo, config)
    if not diceInfo then
        return
    end
    ensureFontLoaded()

    local leftSafeX, offsetY = getSafeHudMargins()
    local x = math.max(config.OVERLAY_X, leftSafeX)
    local y = config.OVERLAY_Y + offsetY
    local scale = config.TEXT_SCALE
    local lh = config.LINE_HEIGHT
    local maxChars = config.MAX_CHARS_PER_LINE
    local activePips = diceInfo.pips

    if activePips and DiceRooms[activePips] then
        local cur = DiceRooms[activePips]
        drawShadowedLine("DICE ROOM [" .. tostring(activePips) .. "-PIP]", x, y, scale * 1.12, "gold")
        y = y + lh + 3

        for _, line in ipairs(wrapText(cur.detail, maxChars)) do
            drawShadowedLine(line, x, y, scale, "white")
            y = y + lh
        end
        y = y + 4
        drawShadowedLine("All Dice Rooms (1-6):", x, y, scale, "amber")
        y = y + lh + 1
    else
        drawShadowedLine("DICE ROOMS (1-6 PIPS)", x, y, scale * 1.12, "gold")
        y = y + lh + 3
    end

    for pips = 1, 6 do
        local info = DiceRooms[pips]
        local isCurrent = (activePips == pips)
        local marker = isCurrent and "> " or "  "
        local colorKey = isCurrent and "gold" or "muted"
        drawShadowedLine(marker .. tostring(pips) .. ": " .. info.short, x, y, scale * 0.95, colorKey)
        y = y + lh
    end
end

function Overlay.renderTabOverlay(snapshot, state, config, opacity)
    if not snapshot then
        return
    end
    local alpha = opacity or 1.0
    if alpha <= 0.01 then
        return
    end
    ensureFontLoaded()

    local screenW = Isaac.GetScreenWidth()
    local screenH = Isaac.GetScreenHeight()
    local leftSafeX, offsetY, rightSafeMargin = getSafeHudMargins()
    local leftX = math.max(config.TAB_MARGIN_X, leftSafeX)
    local rightEdge = screenW - rightSafeMargin
    local rightX = math.max(math.floor(screenW * 0.50), rightEdge - 138)
    local topY = config.TAB_TOP_Y + offsetY
    local scale = config.TAB_TEXT_SCALE
    local lh = config.TAB_LINE_HEIGHT
    local colChars = config.TAB_COLUMN_CHARS
    local maxY = screenH - 14 - offsetY

    -- ================= LEFT COLUMN: CURRENT LOADOUT =================
    local y = topY
    drawShadowedLine("ISAAC AUX - LOADOUT", leftX, y, scale * 1.1, "gold", alpha)
    y = y + lh + 3

    -- Active items
    if #snapshot.actives > 0 then
        drawShadowedLine("Active Items:", leftX, y, scale, "amber", alpha)
        y = y + lh
        for _, a in ipairs(snapshot.actives) do
            if y > maxY then break end
            local label = "[" .. a.slotLabel .. "] " .. a.name
            drawShadowedLine(truncate(label, colChars), leftX, y, scale, "white", alpha)
            y = y + lh
            if a.effect ~= "" and y <= maxY then
                drawShadowedLine("  " .. truncate(a.effect, colChars - 2), leftX, y, scale * 0.92, "muted", alpha)
                y = y + lh
            end
        end
        y = y + 2
    end

    -- Cards / Runes / Soul Stones
    if #snapshot.cards > 0 and y <= maxY then
        drawShadowedLine("Cards / Runes:", leftX, y, scale, "blue", alpha)
        y = y + lh
        for _, c in ipairs(snapshot.cards) do
            if y > maxY then break end
            drawShadowedLine(truncate(c.name .. " [" .. c.category .. "]", colChars), leftX, y, scale, "white", alpha)
            y = y + lh
            if c.effect ~= "" and y <= maxY then
                drawShadowedLine("  " .. truncate(c.effect, colChars - 2), leftX, y, scale * 0.92, "muted", alpha)
                y = y + lh
            end
        end
        y = y + 2
    end

    -- Trinkets (Held + Gulped)
    if #snapshot.trinkets > 0 and y <= maxY then
        drawShadowedLine("Trinkets:", leftX, y, scale, "amber", alpha)
        y = y + lh
        for _, t in ipairs(snapshot.trinkets) do
            if y > maxY then break end
            local tag = t.isGolden and " [GOLD]" or (t.gulped and " [GULPED]" or "")
            local colorKey = t.isGolden and "gold" or "white"
            drawShadowedLine(truncate(t.name .. tag, colChars), leftX, y, scale, colorKey, alpha)
            y = y + lh
            if t.effect ~= "" and y <= maxY then
                drawShadowedLine("  " .. truncate(t.effect, colChars - 2), leftX, y, scale * 0.92, "muted", alpha)
                y = y + lh
            end
        end
        y = y + 2
    end

    -- Passive Collectibles (scrollable with [ / ])
    local passives = snapshot.passives
    local totalP = #passives
    if y <= maxY then
        local maxVisP = config.TAB_MAX_PASSIVES
        local startP = math.max(1, math.min(state.leftScroll + 1, math.max(1, totalP - maxVisP + 1)))
        local endP = math.min(totalP, startP + maxVisP - 1)
        local pHeader = "Passives (" .. tostring(totalP) .. ")"
        if totalP > maxVisP then
            pHeader = pHeader .. " [" .. tostring(startP) .. "-" .. tostring(endP) .. " | [ / ]]"
        end
        drawShadowedLine(pHeader, leftX, y, scale, "cyan", alpha)
        y = y + lh

        if totalP == 0 then
            drawShadowedLine("  None yet.", leftX, y, scale, "muted", alpha)
        else
            for i = startP, endP do
                if y > maxY then break end
                local p = passives[i]
                local qBadge = p.quality ~= nil and (" [Q" .. tostring(p.quality) .. "]") or ""
                local pColorKey = (p.quality ~= nil and QUALITY_COLOR_KEYS[p.quality]) or "white"
                drawShadowedLine(truncate(p.name .. qBadge, colChars), leftX, y, scale, pColorKey, alpha)
                y = y + lh
                if p.effect ~= "" and y <= maxY then
                    drawShadowedLine("  " .. truncate(p.effect, colChars - 2), leftX, y, scale * 0.90, "muted", alpha)
                    y = y + lh
                end
            end
        end
    end

    -- ================= RIGHT COLUMN: BUILD SYNERGIES / DICE GUIDE =================
    local ry = topY
    if state.showDiceTab then
        drawShadowedLine("DICE ROOMS (1-6) [/ : Synergies]", rightX, ry, scale * 1.05, "gold", alpha)
        ry = ry + lh + 3

        for pips = 1, 6 do
            if ry > maxY then break end
            local d = DiceRooms[pips]
            drawShadowedLine(tostring(pips) .. "-Pip: " .. d.short, rightX, ry, scale, "amber", alpha)
            ry = ry + lh
            for _, line in ipairs(wrapText(d.detail, colChars)) do
                if ry > maxY then break end
                drawShadowedLine("  " .. line, rightX, ry, scale * 0.92, "white", alpha)
                ry = ry + lh
            end
            ry = ry + 2
        end
    else
        local syns = snapshot.buildSynergies
        local totalS = #syns
        local maxVisS = config.TAB_MAX_SYNERGIES
        local startS = math.max(1, math.min(state.rightScroll + 1, math.max(1, totalS - maxVisS + 1)))
        local endS = math.min(totalS, startS + maxVisS - 1)

        local sHeader = "BUILD SYNERGIES (" .. tostring(totalS) .. ") [/ : Dice]"
        drawShadowedLine(sHeader, rightX, ry, scale * 1.05, "green", alpha)
        ry = ry + lh + 2
        if totalS > maxVisS then
            drawShadowedLine(
                "Showing " .. tostring(startS) .. "-" .. tostring(endS) .. " (, / . to scroll)",
                rightX,
                ry,
                scale * 0.9,
                "muted",
                alpha
            )
            ry = ry + lh + 1
        end

        if totalS == 0 then
            drawShadowedLine("No active synergies in current build.", rightX, ry, scale, "muted", alpha)
        else
            for i = startS, endS do
                if ry > maxY then break end
                local s = syns[i]
                local style = SYNERGY_STYLE[s.type] or SYNERGY_STYLE.note
                local titleLine = style.tag .. s.nameA .. " + " .. s.nameB
                drawShadowedLine(truncate(titleLine, colChars), rightX, ry, scale, style.colorKey, alpha)
                ry = ry + lh
                for _, line in ipairs(wrapText(s.text, colChars - 2)) do
                    if ry > maxY then break end
                    drawShadowedLine("  " .. line, rightX, ry, scale * 0.92, "white", alpha)
                    ry = ry + lh
                end
                ry = ry + 2
            end
        end
    end
end

return Overlay
