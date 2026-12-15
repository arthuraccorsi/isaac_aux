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

    -- Hotkeys (layout-safe across US-ANSI, PT-BR ABNT2, and ISO keyboards)
    -- Each navigation action supports both standard letters and Numpad keys.
    TOGGLE_KEY = Keyboard.KEY_F2,
    TAB_OVERLAY_KEY = Keyboard.KEY_TAB,

    SCROLL_UP_KEYS = { Keyboard.KEY_I, Keyboard.KEY_KP_8 },
    SCROLL_DOWN_KEYS = { Keyboard.KEY_K, Keyboard.KEY_KP_2 },

    TAB_RIGHT_SCROLL_UP_KEYS = { Keyboard.KEY_U, Keyboard.KEY_KP_4 },
    TAB_RIGHT_SCROLL_DOWN_KEYS = { Keyboard.KEY_O, Keyboard.KEY_KP_6 },
    TAB_RIGHT_MODE_KEYS = { Keyboard.KEY_J, Keyboard.KEY_KP_5 },

    -- Lines scrolled per press in the TAB right-hand detail panel
    TAB_RIGHT_SCROLL_STEP = 3,

    -- Live HUD overlay layout (auto-adjusted for HUD Offset & Found HUD)
    OVERLAY_X = 16,
    OVERLAY_Y = 76,
    TEXT_SCALE = 0.65,
    LINE_HEIGHT = 10,
    MAX_CHARS_PER_LINE = 48,
    MAX_VISIBLE_SYNERGIES = 5,

    -- TAB overlay 2-column layout (auto-adjusted for HUD Offset, Found HUD & Extra HUD)
    TAB_MARGIN_X = 12,
    TAB_TOP_Y = 72,
    TAB_TEXT_SCALE = 0.58,
    TAB_LINE_HEIGHT = 9,
    TAB_LEFT_WIDTH = 134,
    TAB_LEFT_CHARS = 26,

    -- Re-evaluate inventory synergies every N render frames while near the same pickup
    CACHE_REFRESH_FRAMES = 10,
}
