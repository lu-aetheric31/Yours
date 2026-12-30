# Floe Post

![Floe Post](docs/store/header.png)

A penguin, a bag of letters and a bay with no brakes. Slide across the ice, collect the mail and reach the red postbox. Every ten deliveries, someone on the coast writes back.

Floe Post is an offline, single-player puzzle game built in Godot 4.8. There are 40 campaign routes, four illustrated coasts and a daily puzzle drawn from 60 extra routes with four orientations. No timer or move limit. A gold stamp marks a shortest solution.

## Play

Open `project.godot` in Godot 4.8 and press F5. On macOS, the included `Play Floe Post.command` can find the editor in Applications, a sibling Engine folder, or on PATH. Standalone builds run without the editor. See the [play guide](docs/Play.txt).

| Action | Keyboard | Gamepad |
| --- | --- | --- |
| Move or select a direction | Arrows or WASD | D-pad or left stick |
| Confirm | Enter or Space | A |
| Undo | Z or Backspace | X |
| Restart | R | Back |
| Hint | H | Y |
| Pause or back | Esc | Start or B |
| Change coast | Q or E | LB or RB |

Click in the direction you want to travel. Right-click to undo. F11 switches fullscreen. Switch to reduced motion in Settings or change your outfit after earning 3, 10, 20 or 40 gold stamps.

![A delivery across Glass Strait](docs/store/route25.png)

## Build and test

Use Godot 4.8 stable with matching desktop export templates. The runtime uses Godot alone. Packaging uses Python 3 and the standard library.

```sh
export GODOT="/path/to/godot"
tools/check.sh
python3 tools/package.py
```

The packaging script works in a temporary copy and creates separate folders and ZIPs in `build/`. Pass `Windows`, `Linux` or `macOS` to select one target. For unpacked templates, set `TEMPLATES` to the directory containing `macos.zip`, `linux_release.x86_64` and `windows_release_x86_64.exe`. Build the Mac version on macOS for local signing and validation.

- `game/ice.gd` defines movement and the breadth-first search behind hints. Each state records a tile, collected mail and missing ice.
- `game/main.gd` handles input, animation, saving and navigation. `game/logbook.gd` stores a replay of the current campaign route and best scores in `user://post.cfg`.
- `game/ink.gd`, `game/coast.gd` and `game/view.gd` paint the sprites, bitmap text, sky, water, boards and menus.
- `tools/chart_routes.py` builds the route book. The shipped levels are fixed in `game/routes.gd`. Changing their order affects existing saves.
- `tools/check.sh` traces 280 optimal solutions, checks a temporary profile and plays the campaign plus a daily route. To check an exported executable, launch it with `-- --test --check-delivery`. It plays the first puzzle using a disposable profile and exits from the menu.
- `tools/capsules.gd` and `tests/capture.gd` generate the [store art and screenshots](docs/store). Run the latter with `-- --test` in a graphical session. See [Steam release notes](docs/Steam.md).

## Credits

Game design, code, pixel art, level design, dialogue and procedural sound effects by OpenAI Codex. Instrumental score generated for this game with OpenAI Sound and edited into a one-minute loop. All game assets are bundled locally.

Godot is distributed under the [MIT license](https://godotengine.org/license/). See [engine and bundled component notices](docs/GODOT-NOTICES.txt).

## Browser playtest

Run `python3 tools/build_web.py` to create the self-contained HTML game and
playtest ZIP in `build/`. Open the HTML file in a modern browser. The browser
edition uses the same route book and movement rules with a Canvas renderer.
Run `node tests/web.cjs` to verify all browser layouts at par. Browser saves
use local storage when available. Desktop builds remain available separately.
