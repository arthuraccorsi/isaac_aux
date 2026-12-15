-- Configuration for Isaac Aux mod.
-- Edit these values to customize overlay placement, hotkeys, and behavior.

return {
    -- Maximum distance (in world units) from the player to inspect a pickup
    DETECT_RADIUS = 135,

    -- If false, collectible pedestals stay hidden during Curse of the Blind
    SHOW_UNDER_BLIND = false,

    -- Show full inventory & build synergies overlay while holding TAB / Map button
    SHOW_ON_TAB = true,

    -- Automatically show Dice Room 1-6 pip guide when inside a Dice Room
    SHOW_DICE_ROOM_GUIDE = true,

    -- Hotkeys (Repentance Keyboard enum)
    TOGGLE_KEY = Keyboard.KEY_F2,
    TAB_OVERLAY_KEY = Keyboard.KEY_TAB,
    SCROLL_UP_KEY = Keyboard.KEY_LEFT_BRACKET,
    SCROLL_DOWN_KEY = Keyboard.KEY_RIGHT_BRACKET,
    TAB_RIGHT_SCROLL_UP = Keyboard.KEY_COMMA,
    TAB_RIGHT_SCROLL_DOWN = Keyboard.KEY_PERIOD,
    TAB_RIGHT_MODE_KEY = Keyboard.KEY_SLASH,

    -- Live HUD overlay layout (top-left, below hearts/coins/bombs/keys)
    OVERLAY_X = 16,
    OVERLAY_Y = 76,
    TEXT_SCALE = 0.65,
    LINE_HEIGHT = 10,
    MAX_CHARS_PER_LINE = 48,
    MAX_VISIBLE_SYNERGIES = 5,

    -- TAB overlay 2-column layout (keeps center gameplay area and top HUD clear)
    TAB_MARGIN_X = 12,
    TAB_TOP_Y = 72,
    TAB_TEXT_SCALE = 0.58,
    TAB_LINE_HEIGHT = 9,
    TAB_COLUMN_CHARS = 34,
    TAB_MAX_PASSIVES = 8,
    TAB_MAX_SYNERGIES = 7,

    -- Re-evaluate inventory synergies every N render frames while near the same pickup
    CACHE_REFRESH_FRAMES = 10,
}
