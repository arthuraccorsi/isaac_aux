# Isaac Aux

An offline in-game HUD helper mod for **The Binding of Isaac: Repentance**.

![Isaac Aux active in-game](mod_activated.png)

## Features

- **Nearby Pickup Inspector**: Shows quality, effects, and live `[SYNERGY]`, `[OVERRIDE]`, `[ANTI]`, and `[NOTE]` interactions with your current build when near collectibles, trinkets, cards, or runes.
- **TAB Overlay**: Hold `TAB` to view your full loadout and active build synergies (follows your in-game **Map Opacity** setting).
- **Dice Room Guide**: Automatically shows the 1–6 pip effect when inside a Dice Room.
- **HUD-Aware**: Automatically stays clear of your HUD Offset, Found HUD stats, and Extra HUD icons.

## Install

**Option 1 — Script (Windows)**

Run from the repo folder in PowerShell:

```powershell
.\scripts\install_mod.ps1
```

**Option 2 — Manual Copy**

Copy the `mod` folder into your game's `mods` directory and rename it to `isaac_aux`:

```text
C:\Program Files (x86)\Steam\steamapps\common\The Binding of Isaac Rebirth\mods\isaac_aux
```

## Activate In-Game

1. Open **The Binding of Isaac: Repentance** and go to **Mods**.
2. Select **Isaac Aux** to enable it (make sure mods aren't globally disabled with `Tab`).
3. Start or continue a run.

> Note: Like all Repentance mods, achievements are disabled until you have defeated **Mom** once on that save file without mods.

## Controls

| Key | Action |
| --- | --- |
| `F2` | Toggle mod ON / OFF |
| Hold `TAB` | Show loadout, full item details & build synergies overlay |
| `I` / `K` or `Numpad 8` / `2` | Move item cursor in `TAB` overlay / scroll nearby pickup interactions |
| `U` / `O` or `Numpad 4` / `6` | Scroll full description & synergies panel while holding `TAB` |
| `J` or `Numpad 5` | Switch right panel (`Details + Synergies` / `All Synergies` / `Dice Rooms`) |

Settings and hotkeys can be customized in [`mod/src/config.lua`](mod/src/config.lua).

## Attribution & Disclaimer

- Item, trinket, card, and synergy text in `mod/data/` is adapted from [The Binding of Isaac: Rebirth Wiki](https://bindingofisaacrebirth.wiki.gg) contributors under [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/).
- *The Binding of Isaac* is a trademark of Edmund McMillen and Nicalis, Inc. This is an unofficial fan-made mod.
