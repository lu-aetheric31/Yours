# Floe Post

![Floe Post](docs/store/header.png)

**Skate a flight path. Send a paper bird. Cross the bridge it folds for you.**

Floe Post is an offline puzzle game for one player, built in Godot 4.8. It has 88 campaign puzzles and a daily delivery. Take as long as you like. Collect every letter and reach the red mailbox in the fewest moves to earn a gold stamp.

## Paper Wings

Your last one, two or three slides become a paper bird's flight plan. Skate two tiles east and two north. The bird will trace that same corner from its own perch, laying envelopes across the water. You might skate away from your destination just to draw the bridge that takes you there.

![Two slides recorded on the flight ticket in Dog Ear](docs/store/paper-wings.png)

Send from solid ice. The dotted line shows where the bird will fly. Each new flight replaces the last bridge, and red crosses mark the pieces you will lose.

- **Paper Strait** introduces the first eight crossings. Record distance as well as direction and use perches to stop a slide.
- **Bellwater** has floating bells only the bird can ring. They stay rung when you lift the bridge.
- **Clockwind Cape** puts pinwheels in the flight path. Each turns the rest of the path clockwise, even midway through a slide.
- **Mirror Reach** gives your flight plan to two birds at once. The purple one swaps east and west. Together they make a single bridge.

![Two birds folding a bridge from opposite ends](docs/store/twin-flight.png)

Each slide and each send costs one move. Open How to Fly or the Flight Book from pause. After each delivery, choose Watch Replay to see your own solution again. A letter arrives from the coast every eight flights.

## Night Shift

The fishing fleet has lost sight of shore. Choose Night Shift from the menu to start 16 new deliveries across Wickwater and Ember Narrows. You can start here even on a fresh save.

Fly through a glowing lantern to pick up a spark. Each bird carries one spark at a time and spends it at the next dark lantern. A new light stays lit when the paper bridge disappears. On your next flight, that lamp can supply a spark of its own. Watch the gold dots to see the handoff, then skate the bridge to deliver your letters.

![Twin birds carrying sparks home across Ember Narrows](docs/store/night-shift.png)

## Coast Route and Daily Post

The original 40 routes, four coasts and their postcards remain playable. Daily Post picks from 60 extra boards in four orientations. All three campaigns save separately and contribute gold stamps toward the same outfits.

## Play

Open `project.godot` in Godot 4.8 and press F5. On macOS, the included `Play Floe Post.command` can find the editor in Applications, a sibling Engine folder, or on PATH. Standalone builds run without the editor. See the [play guide](docs/Play.txt).

| Action | Keyboard | Gamepad |
| --- | --- | --- |
| Move or select a direction | Arrows or WASD | D-pad or left stick |
| Confirm or send the bird | Enter or Space | A |
| Undo | Z or Backspace | X |
| Restart | R | Back |
| Hint | H | Y |
| Pause or back | Esc | Start or B |
| Change coast | Q or E | LB or RB |

Click in the direction you want to travel or click Send on the flight plan. Right-click to undo. F11 switches fullscreen. Switch to reduced motion in Settings or change your outfit after earning 3, 10, 20 or 40 gold stamps.

![A delivery across Glass Strait](docs/store/route25.png)

## Build and test

Use Godot 4.8 stable with matching desktop export templates. The runtime uses Godot alone. Packaging uses Python 3 and the standard library.

```sh
export GODOT="/path/to/godot"
tools/check.sh
python3 tools/package.py
```

The packaging script works in a temporary copy and creates separate folders and ZIPs in `build/`. Pass `Windows`, `Linux` or `macOS` to select one target. For unpacked templates, set `TEMPLATES` to the directory containing `macos.zip`, `linux_release.x86_64` and `windows_release_x86_64.exe`. Build the Mac version on macOS for local signing and validation.

- `game/ice.gd` handles skating and the shortest-path search for hints. `game/wings.gd` adds recorded slides, bells and a replaceable bridge. Flight previews, play and hints all use the same paths.
- `game/main.gd` handles input, animation, replays and menus. `game/logbook.gd` stores best scores and the moves in each active campaign in `user://post.cfg`. Older profiles start Paper Wings with their coast progress intact.
- `game/ink.gd`, `game/coast.gd`, `game/folds.gd`, `game/air_view.gd` and `game/view.gd` draw the game.
- `tools/chart_routes.py` builds the original route book. The shipped boards are fixed in `game/routes.gd` and `game/airmail.gd`. Changing their order affects existing saves.
- `tools/check.sh` verifies par on 328 layouts, checks a temporary profile, plays all three campaigns and a daily route, and watches all 48 flight replays. It also checks that every new route needs a flight and that wind, twins and spark relays matter to the shortest solutions.
- Launch an exported game with `-- --test --check-delivery` to play the first Paper Wings and Night Shift flights with a disposable profile and exit.
- `tools/capsules.gd`, `tests/capture.gd` and `tests/flight_capture.gd` generate the [store art and screenshots](docs/store). Use a graphical session and pass `-- --test` to the two capture scripts. See the [Steam release notes](docs/Steam.md).

## Credits

Game design, code, pixel art, level design, dialogue and procedural sound effects by OpenAI Codex. Instrumental score generated for this game with OpenAI Sound and edited into a one-minute loop. All game assets are bundled locally.

Godot is distributed under the [MIT license](https://godotengine.org/license/). See [engine and bundled component notices](docs/GODOT-NOTICES.txt).

## Browser playtest

Godot remains the main game. The browser edition is a small, offline copy for playtesting. It includes 16 Night Shift flights, 32 Paper Wings flights, all 40 Coast Route deliveries and Daily Post. It reads the charts, chapter introductions and letters from the Godot project at build time and uses a separate Canvas renderer.

Run `python3 tools/build_web.py` to create `build/Floe-Post-Browser-Playtest.zip`. Share that ZIP. Players extract it and open `Floe Post.html` in a current browser. The HTML contains all art, game data and music. No server or installation is needed. The build checks that both the compressed and extracted files fit under 20 MB.

Choose **Night Shift** or **Paper Wings**, then **Take Flight**. Skate with the arrow keys and press Space or click Send to launch the bird. The browser stores progress in a separate profile when local storage is available. Keeping the same browser and file location helps preserve progress across playtest updates.

Run `node tests/web.cjs` to build and test the HTML, or pass the path to an extracted HTML file to test it directly. Set `GODOT` to the Godot executable to also compare all flight previews and possible moves along the shortest routes against the main game. To refresh the paper bird and bridge sprites, run `"$GODOT" --script tools/web_wings.gd` in a graphical session before rebuilding the HTML.
