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
    if not text or text == "" then
        return
    end
    local palette = getPalette(alpha)
    local color = palette[colorKey] or palette.white
    font:DrawStringScaledUTF8(text, x + 1, y + 1, scale, scale, palette.shadow, 0, false)
    font:DrawStringScaledUTF8(text, x, y, scale, scale, color, 0, false)
end

local function getTitleColorKey(info)
    if info.kind == "collectible" or info.kind == "passive" or info.kind == "active" then
        if info.quality ~= nil and QUALITY_COLOR_KEYS[info.quality] then
            return QUALITY_COLOR_KEYS[info.quality]
        end
        return info.kind == "active" and "amber" or "white"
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
            synHeader = synHeader .. " [" .. tostring(startIdx) .. "-" .. tostring(endIdx) .. " | I/K or Num8/2]"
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

local function pushLine(lines, text, colorKey, scaleMult)
    table.insert(lines, {
        text = text or "",
        colorKey = colorKey or "white",
        scaleMult = scaleMult or 1.0,
    })
end

local function appendWrapped(lines, text, maxChars, colorKey, scaleMult, firstPrefix, contPrefix)
    local wrapped = wrapText(text, maxChars)
    local fp = firstPrefix or ""
    local cp = contPrefix or ""
    for idx, line in ipairs(wrapped) do
        pushLine(lines, (idx == 1 and fp or cp) .. line, colorKey, scaleMult)
    end
end

local function appendSynergies(lines, syns, maxChars)
    if #syns == 0 then
        pushLine(lines, "No active synergies in current build.", "muted", 0.95)
        return
    end
    for _, s in ipairs(syns) do
        local style = SYNERGY_STYLE[s.type] or SYNERGY_STYLE.note
        local titleLine = style.tag .. s.nameA .. " + " .. s.nameB
        appendWrapped(lines, titleLine, maxChars, style.colorKey, 1.0)
        appendWrapped(lines, s.text, maxChars - 2, "white", 0.94, "  ", "  ")
        pushLine(lines, "", "white", 1.0)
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
    local leftWidth = config.TAB_LEFT_WIDTH or 134
    local rightX = math.min(leftX + leftWidth, math.max(leftX + 95, rightEdge - 140))
    local topY = config.TAB_TOP_Y + offsetY
    local scale = config.TAB_TEXT_SCALE
    local lh = config.TAB_LINE_HEIGHT
    local leftChars = config.TAB_LEFT_CHARS or 26
    local rightPixelWidth = math.max(110, rightEdge - rightX)
    local rightChars = math.max(26, math.floor(rightPixelWidth / (scale * 7.6)))
    local maxY = screenH - 14 - offsetY

    -- ================= LEFT COLUMN: SELECTABLE LOADOUT LIST =================
    local allItems = snapshot.allItems or {}
    local totalItems = #allItems
    local ly = topY

    local leftHeader = "LOADOUT (" .. tostring(totalItems) .. ") [I/K | Num8/2]"
    drawShadowedLine(leftHeader, leftX, ly, scale * 1.05, "gold", alpha)
    ly = ly + lh + 3

    local visibleRows = math.max(3, math.floor((maxY - ly) / lh))
    if totalItems == 0 then
        drawShadowedLine("No items collected yet.", leftX, ly, scale, "muted", alpha)
    else
        state.selectedIdx = math.max(1, math.min(state.selectedIdx or 1, totalItems))
        state.leftScroll = state.leftScroll or 0

        if state.selectedIdx - 1 < state.leftScroll then
            state.leftScroll = state.selectedIdx - 1
        elseif state.selectedIdx > state.leftScroll + visibleRows then
            state.leftScroll = state.selectedIdx - visibleRows
        end
        state.leftScroll = math.max(0, math.min(state.leftScroll, math.max(0, totalItems - visibleRows)))

        local startIdx = state.leftScroll + 1
        local endIdx = math.min(totalItems, startIdx + visibleRows - 1)

        for i = startIdx, endIdx do
            local item = allItems[i]
            local isSelected = (i == state.selectedIdx)
            local prefix = isSelected and "> " or "  "
            local badge = item.badge and ("[" .. item.badge .. "] ") or ""
            local label = prefix .. badge .. item.name
            local colorKey = isSelected and "gold" or getTitleColorKey(item)
            drawShadowedLine(truncate(label, leftChars), leftX, ly, scale, colorKey, alpha)
            ly = ly + lh
        end
    end

    -- ================= RIGHT COLUMN: FULL DETAILS / BUILD SYNERGIES / DICE =================
    local mode = state.rightMode or 1
    local rightLines = {}
    local headerTitle = ""
    local headerColor = "cyan"

    if mode == 1 then
        headerTitle = "DETAILS + SYNERGIES [J | Num5]"
        headerColor = "cyan"

        local selected = totalItems > 0 and allItems[state.selectedIdx] or nil
        if selected then
            local title = selected.name .. " [" .. (selected.badge or "ITEM") .. "]"
            appendWrapped(rightLines, title, rightChars, getTitleColorKey(selected), 1.06)
            if selected.effects and #selected.effects > 0 then
                for _, eff in ipairs(selected.effects) do
                    appendWrapped(rightLines, eff, rightChars - 2, "white", 0.96, "- ", "  ")
                end
            else
                pushLine(rightLines, "- No description available.", "muted", 0.95)
            end
            if selected.goldenEffect and #selected.goldenEffect > 0 then
                appendWrapped(rightLines, "Golden: " .. selected.goldenEffect, rightChars - 2, "gold", 0.96, "* ", "  ")
            end
            pushLine(rightLines, "", "white", 1.0)
        end

        local syns = snapshot.buildSynergies or {}
        pushLine(rightLines, "BUILD SYNERGIES (" .. tostring(#syns) .. ")", "green", 1.02)
        appendSynergies(rightLines, syns, rightChars)
    elseif mode == 2 then
        local syns = snapshot.buildSynergies or {}
        headerTitle = "BUILD SYNERGIES (" .. tostring(#syns) .. ") [J | Num5]"
        headerColor = "green"
        appendSynergies(rightLines, syns, rightChars)
    else
        headerTitle = "DICE ROOMS (1-6) [J | Num5]"
        headerColor = "gold"
        for pips = 1, 6 do
            local d = DiceRooms[pips]
            pushLine(rightLines, tostring(pips) .. "-Pip: " .. d.short, "amber", 1.0)
            appendWrapped(rightLines, d.detail, rightChars - 2, "white", 0.94, "  ", "  ")
            pushLine(rightLines, "", "white", 1.0)
        end
    end

    local ry = topY
    drawShadowedLine(headerTitle, rightX, ry, scale * 1.05, headerColor, alpha)
    ry = ry + lh + 2

    local visibleRightLines = math.max(3, math.floor((maxY - ry) / lh))
    local totalRightLines = #rightLines
    state.maxRightScroll = math.max(0, totalRightLines - visibleRightLines)
    state.rightScroll = math.max(0, math.min(state.rightScroll or 0, state.maxRightScroll))

    if state.maxRightScroll > 0 then
        local pct = math.floor(((state.rightScroll + visibleRightLines) / totalRightLines) * 100)
        drawShadowedLine(
            "Scroll [U/O | Num4/6] (" .. tostring(pct) .. "%)",
            rightX,
            ry,
            scale * 0.9,
            "muted",
            alpha
        )
        ry = ry + lh + 1
        visibleRightLines = math.max(2, math.floor((maxY - ry) / lh))
        state.maxRightScroll = math.max(0, totalRightLines - visibleRightLines)
        state.rightScroll = math.max(0, math.min(state.rightScroll, state.maxRightScroll))
    end

    local startLine = state.rightScroll + 1
    local endLine = math.min(totalRightLines, startLine + visibleRightLines - 1)
    for i = startLine, endLine do
        local entry = rightLines[i]
        drawShadowedLine(entry.text, rightX, ry, scale * entry.scaleMult, entry.colorKey, alpha)
        ry = ry + lh
    end
end

return Overlay
