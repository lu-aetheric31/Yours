# Floe Post on Steam

## Store copy

**Short description**

Carry a bag of letters across a bay with no brakes. Plan each slide, cross cracking ice and ride star tunnels through 40 wintry puzzles. Take your time, or chase a gold stamp on every delivery.

**About the game**

The lighthouse keeper is waiting for a letter. The cook is missing a recipe. Somewhere out beyond the last stretch of ice, an envelope has your name on it.

You play a little penguin on the coastal mail run. One push sends you sliding until you hit an edge, a rock or a place to stop. Pick up every letter on your way to the mailbox. A shortcut across thin ice might disappear behind you, and a pair of purple stars might take you exactly where you need to go.

- Deliver the mail across four coasts and collect postcards from the people you meet.
- Solve 40 routes at your own pace with unlimited undo and hints that work from your current position.
- Match the shortest routes to collect gold stamps and unlock new hats and scarves.
- Return for a daily puzzle that works offline.

**Suggested tags**

Puzzle, Logic, Cozy, Pixel Graphics, Singleplayer, Cute, Relaxing

## Build handoff

The release folders produced by the packaging script contain the game, play guide and engine notices. Keep each folder as a separate platform depot. Each folder has its own matching game data.

| Target | Launch item |
| --- | --- |
| Windows x86-64 | Floe Post.exe |
| Linux x86-64 | Floe Post.x86_64 |
| macOS universal | Floe Post.app |

These playtest builds run offline. There is no Steamworks SDK integration, login, telemetry, monetization, in-game purchase, Steam achievement or cloud save configuration. All progress is local. The Mac build uses an ad-hoc signature for local testing and has no notarization. The Windows executable is unsigned.

Before a public release, test installation, launch, saving, controllers and resolution changes on the actual target machines. The current smoke test runs on macOS. Review platform signing, store materials, the final content survey and the game title before submission. No app ID or publisher account is embedded in the files.

## Store artwork

The [store folder](store) includes main, small, header and vertical capsules and five 1920 × 1080 gameplay captures. The screenshots are integer-scaled from the native 640 × 360 pixel canvas. See Valve's [store graphical asset guidance](https://partner.steamgames.com/doc/store/assets/standard).

## Suggested content survey disclosure

OpenAI Codex was used to develop the game, including its code, puzzles, pixel art, text and sound effects. OpenAI Sound generated the instrumental score during production. The artwork and layouts are rendered from fixed game data and drawing instructions. The game runs offline and does not call AI services during play.

Review this wording against the final build and Valve's [Content Survey](https://partner.steamgames.com/doc/gettingstarted/contentsurvey). Publishing costs are separate from game development. See [Steam Direct](https://partner.steamgames.com/doc/gettingstarted/appfee).
