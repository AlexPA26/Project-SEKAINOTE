# SEKAIRUNE

**SEKAIRUNE** is an early fangame RPG prototype that combines turn-based battle mechanics inspired by **DELTARUNE** with characters and themes from **Project SEKAI**.

The project is currently a playable technology and gameplay prototype. Many systems, visuals, sounds, names, characters, and mechanics are placeholders taken from or inspired by DELTARUNE and other sources. It is not a finished Project SEKAI or DELTARUNE game.

> SEKAIRUNE is a non-commercial fan project. Project SEKAI and DELTARUNE belong to their respective owners.

## Prototype Features

- Overworld exploration
- Debug spawning of battle enemies
- A single-player battle party
- Fight, Act, Item, Defend, and Spare menus
- Enemy targeting
- Timing-based attack sequences
- Enemy bullet-dodging phases
- TP and graze systems
- Enemy dialogue speech bubbles
- JSON-based enemy stats, attacks, acts, and dialogue
- Normal and debug battle states

## Controls

### Overworld

| Key | Action |
| --- | --- |
| Arrow keys or WASD | Move |
| C | Open test dialogue |
| N | Spawn the Rudinn test enemy |
| TAB | Open the Flixel debug overlay |

### Menus and Dialogue

| Key | Action |
| --- | --- |
| Z or Enter | Confirm |
| X or Escape | Cancel or go back |
| Arrow keys | Navigate |
| 1 | Return to/debug the player turn |
| B | Trigger the debug victory state |

During enemy attack phases, use the arrow keys or WASD to move the soul.

## Current Prototype Content

The currently configured enemy is a Rudinn-style test enemy loaded from:

`assets/data/enemies/rudinn_dummy.json`

This enemy provides placeholder:

- HP and battle stats
- Attack patterns
- Act descriptions
- Intro and turn text
- Enemy speech dialogue

The player battle data is loaded from `assets/data/player.json`. The battle currently uses only Kris as the active party member.

## Running the Project

This project uses **HaxeFlixel** and Lime.

1. Install Haxe.
2. Install HaxeFlixel and the required Lime/OpenFL dependencies.
3. Open the project directory in a terminal.
4. Run:

```powershell
lime test windows
```

## Project Structure

- `source/main/PlayState.hx` - Overworld state and debug controls
- `source/main/battle/BattleSubState.hx` - Main battle flow
- `source/main/battle/EnemyBattle.hx` - Enemy battle sprite and stats
- `source/main/battle/enemy/EnemyAttack.hx` - Enemy attack phase and soul movement
- `source/main/battle/enemy/EnemySpeech.hx` - Enemy speech-bubble rendering
- `source/main/battle/attack/` - Player timing and enemy attack patterns
- `assets/data/enemies/` - Enemy JSON data
- `assets/images/` - Battle, character, UI, and placeholder art
- `assets/sounds/` - Battle and dialogue audio
- `assets/music/` - Battle music

## Editing Content

### Enemy Dialogue

Enemy pre-attack dialogue is stored in the `dialogues` array of the enemy JSON file:

```json
"dialogues":
[
    {
        "text": "Rudinn attacks!",
        "animId": 1,
        "priority": 1,
        "healthCondition": 1
    }
]
```

The dialogue used before an attack is selected in `source/main/battle/BattleSubState.hx` and rendered by `source/main/battle/enemy/EnemySpeech.hx`.

### Enemy Stats and Attacks

Enemy data can be edited in `assets/data/enemies/rudinn_dummy.json`. Available sections include stats, attacks, acts, intro text, turn text, and dialogue.

## Current Placeholders

This repository is intentionally incomplete and may include:

- Temporary DELTARUNE-style UI and fonts
- Temporary enemy sprites
- Placeholder battle backgrounds
- Placeholder combat names and dialogue
- Debug shortcuts
- Incomplete Project SEKAI character integration
- Limited enemy, item, magic, and map content

The codebase should be treated as a prototype for experimenting with battles and project architecture rather than a final release.