# Heels of Hell

**A playable 2D action-horror prototype by Shantell Duran**  
Graduate final project · AI-Assisted Programming · DHUM / DATA 70600 · December 2026

A Black femme pole dancer fights through a supernatural nightclub to recover unpaid earnings, help other dancers, and escape. The game connects representation, labor, and agency to the player's actions.

![Current main floor](docs/images/main-floor.png)

*Current game capture using prepared progress. This image illustrates the game; it is not a timed complete playthrough.*

## Project question

How can Codex help a programmer with limited game-development experience design, build, and test an interactive 2D horror game?

I had programming experience before this project, but game development was new to me. I developed the concept, narrative, character direction, and gameplay rules; worked with Codex on implementation and debugging; and revised the experience through my own checks and informal feedback from my partner and friends who dance.

## Open and play

This repository contains the **Godot source project**. Downloading the source does not create a standalone app or an online playable link.

1. Use the standard **Godot 4.7.2** editor, the version used during development. This project uses GDScript and does not require the .NET/C# editor.
2. Download and extract this repository, or clone it.
3. In Godot's Project Manager, choose **Import** and select the `project.godot` file at the repository root.
4. Allow the artwork and other resources to import. Then open the project and use **Run Project / F5**. Some Mac keyboards require Fn with function keys.
5. Start from the title screen. Use the controls below.

The source records compatibility rendering and a 1280 × 800 design size. The display opens maximized and scales the whole game together. If it runs embedded inside the editor, use a separate game window to try fullscreen.

## Controls

| Action | Control |
|---|---|
| Move | Arrow keys |
| Directional shooting | W, A, S, D |
| Alternative aiming/firing | Mouse aim with Spacebar or left-click |
| Interact | E |
| Retry confirmation | P |
| Lighting toggle | L |
| Fullscreen/windowed | F11 or the on-screen button |

The editor's F2 testing menu can prepare progress to inspect a later area. Those runs are labeled as tests and do not count toward normal best times. Start a fresh game without shortcuts to review the complete route.

## What is implemented

- Three levels across five areas: main floor, VIP lounge, two private suites, and manager's office.
- Safe dancer/customer interactions, dialogue choices, and customer payments.
- Possessed bouncers, a ranged shadow host, supernatural reveals, and a final manager boss.
- Health and stamina supplies, separate recovered and spendable money, and a gun upgrade.
- Keys, room transitions, retained progress at later checkpoints, defeat/retry, staff-pay recovery, celebration, and escape results.
- Approved character artwork, dialogue portraits, an arcade-style opening, and larger-window/fullscreen presentation.

## AI-assisted development

Godot runs the scenes and display. GDScript defines behavior. JSON stores adjustable settings, dialogue, and cast mappings. Codex helped write, explain, debug, and revise implementation and checks. I directed and approved AI-assisted character artwork and evaluated how it worked inside the game. Scott Pilgrim's arcade presentation was a visual influence; no Scott Pilgrim assets are included.

Examples of the programming work:

- **Combat:** named attack phases control warnings, strikes, recovery, and when damage is applied.
- **Money:** earned progress is separate from spendable money; previously recorded rewards cannot pay again.
- **Progress:** a shared `RunState` record keeps keys, defeated enemies, purchases, and story events across rooms and later retries.
- **Iteration:** artwork integration required gun alignment and facing corrections; narrative sequences required collecting pay before celebrating.

## Project layout

| Path | Purpose |
|---|---|
| `project.godot` | Open this file in Godot |
| `scenes/` | Title screen and five playable areas |
| `scripts/` | Movement, combat, dialogue, interface, progress, and display code |
| `data/` | Game settings, dialogue, presentation, and cast records |
| `assets/` | Character artwork, including retained design drafts |
| `audio/` | Existing limited Nia help cue |
| `previews/` | Earlier isolated character-review scenes |
| `tests/` | Selected development checks and instructions |
| `docs/` | Historical development records and planning |

## Evaluation and limits

Playtesting with my partner and dancer friends informed controls, nightclub details, and interface feedback. It was informal feedback rather than a formal participant study. Automated checks exercise specific rules and progression; they do not establish enjoyment, balanced combat, or a natural completion time. The original 5–10 minute target is a design goal, not a validated result.

This is a playable academic prototype. Full music and general sound effects, fuller movement animation, further usability work, and an online browser-play link remain future development. A limited existing help cue is included; the game does not have a complete soundtrack or sound-effects pass.

This sharing copy preserves the gameplay scripts, scenes, data, and artwork. The README has been rewritten for a new reader, editor caches are excluded, export presets use installed templates rather than the creator's local paths, and an old preview saves its capture to Godot's user-data folder. See [development history](docs/DEVELOPMENT_LOG.md), [selected checks](tests/README.md), and [credits](CREDITS.md).
