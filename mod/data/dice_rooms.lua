-- Static Repentance Dice Room reference (1 to 6 pips).

return {
    [1] = {
        short = "Reroll held items (D4)",
        detail = "Rerolls all of your passive and active items into random items from their original pools (D4 effect; keeps story items).",
    },
    [2] = {
        short = "Reroll room pickups (D20)",
        detail = "Rerolls all pickups (hearts, coins, bombs, keys, chests, cards, pills, trinkets) inside this Dice Room (D20 effect).",
    },
    [3] = {
        short = "Reroll floor pickups & trinkets",
        detail = "Rerolls all pickups and trinkets across the entire floor (including shop pickups, excluding item pedestals).",
    },
    [4] = {
        short = "Reroll floor pedestals (D6)",
        detail = "Rerolls all item pedestals across the entire floor (Treasure, Boss, Shop, Devil/Angel rooms; D6 effect).",
    },
    [5] = {
        short = "Restart & reroll floor (Forget Me Now)",
        detail = "Rerolls and restarts the entire current floor from the beginning (Forget Me Now effect).",
    },
    [6] = {
        short = "Reroll everything on floor (D100)",
        detail = "Combines 1, 3, and 4-pip rooms: rerolls all your held items, all pickups/trinkets, and all pedestals on the entire floor.",
    },
}
