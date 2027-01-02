"""Package the main Godot game's charts and art in an offline HTML playtest."""
import base64
import json
from pathlib import Path
import re
import zipfile

root = Path(__file__).resolve().parents[1]
web = root / "web-playtest"
out = root / "build"
limit = 20_000_000


def uri(path, mime):
    return "data:" + mime + ";base64," + base64.b64encode(path.read_bytes()).decode()


def gd_array(file, name, count):
    """Only read the JSON-compatible literals used by the game, never run code."""
    source = (root / "game" / file).read_text(encoding="utf8")
    match = re.search(r"(?m)^\s*(?:const|var)\s+" + name + r"\s*=\s*(?=\[)", source)
    if not match:
        raise ValueError(f"Missing {file} array {name}")
    literal = re.sub(r",\s*\]", "]", source[match.end():])
    value, _ = json.JSONDecoder().raw_decode(literal)
    if len(value) != count:
        raise ValueError(f"Expected {count} items in {file} {name}")
    return value


data = {
    "marks": gd_array("winter.gd", "MARKS", 2),
    "dispatches": gd_array("winter.gd", "DISPATCHES", 12),
    "winter": gd_array("winter.gd", "ROUTES", 12),
    "scenes": gd_array("winter.gd", "SCENES", 13),
    "cast": gd_array("winter.gd", "CAST", 5),
    "choices": gd_array("winter.gd", "REPLIES", 3),
    "answers": gd_array("winter.gd", "ANSWERS", 6),
    "routes": gd_array("routes.gd", "BOOK", 100),
    "charts": gd_array("airmail.gd", "CHARTS", 128),
    "notes": gd_array("world.gd", "NOTES", 20),
    "points": gd_array("world.gd", "POINTS", 20),
    "campaigns": gd_array("world.gd", "CAMPAIGNS", 7),
    "starts": gd_array("world.gd", "STARTS", 7),
    "regions": gd_array("wings.gd", "REGIONS", 16),
    "titles": gd_array("air_view.gd", "titles", 16),
    "briefings": gd_array("air_view.gd", "lines", 16),
    "replies": gd_array("air_view.gd", "mail", 16),
    "cards": gd_array("view.gd", "CARDS", 4),
    "glyphs": json.loads((web / "glyphs.json").read_text()),
    "images": {p.stem: uri(p, "image/png") for p in sorted(web.glob("*.png"))},
    "music": uri(root / "art/winter.ogg", "audio/ogg"),
}
script = "\n".join((web / name).read_text(encoding="utf8") for name in
                   ["rules.js", "game.js", "flight.js", "drift.js", "swing.js", "pocket.js", "courier.js", "world.js", "winter.js", "view.js", "input.js"])
html = """<!doctype html><html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<meta name="color-scheme" content="dark">
<title>Floe Post — Playtest 1.9</title>
<style>
*{box-sizing:border-box}body{margin:0;background:#101936;color:#cbeeff;font:14px system-ui,sans-serif}
main{display:flex;align-items:center;justify-content:center;flex-direction:column;min-height:100vh;min-height:100dvh}
canvas{width:min(100vw,calc((100vh - 98px)*16/9),1280px);display:block;aspect-ratio:16/9;image-rendering:pixelated;touch-action:none;user-select:none;-webkit-user-select:none}
p{margin:8px 0 0;text-align:center;padding:0 12px}button{background:#305083;color:#fffbe9;border:0;padding:9px 14px;border-radius:6px;cursor:pointer}
canvas:fullscreen{width:100vw;height:100vh;object-fit:contain;background:#101936}
@media(max-height:535px){canvas{width:min(100vw,177.7778vh);width:min(100vw,177.7778dvh)}p{display:none}}
@media(max-width:640px) and (orientation:portrait){main:after{content:'Turn your screen sideways for a larger board.';margin-top:12px;color:#ffca58}}
</style></head><body><main>
<canvas width="640" height="360" aria-label="Floe Post. Use arrow keys to skate and Space to send a paper bird, unroll stamps, swing or swap rows.">Enable JavaScript to play.</canvas>
<p>Arrows / WASD to skate · Space to send, unroll, swing or swap · Z undo · H hint · R restart · Esc pause</p>
<p>Click or tap to play with sound. <button id="fs">Fullscreen</button></p></main>
<script>const DATA=""" + json.dumps(data, separators=(",", ":")).replace("<", r"\u003c") + """;
</script><script>""" + script + """</script></body></html>"""

guide = """FLOE POST    /    BROWSER PLAYTEST 1.9

Extract both files, then double-click Floe Post.html in the extracted
folder. Open it in a current browser, outside the email or ZIP preview.
No installation, login or internet connection is needed.

THE LAST WINTER POST
Select Story Campaign on the title screen, press T or use controller X.
Find out what happened to the missing postmaster in 12 deliveries.
Read the letter, then start the delivery or choose a reply. Use arrows
and Enter or the D-pad and A. Your replies change later letters.

Click a numbered tab or use Q and E or the shoulder buttons to revisit
chapters. To change a reply, start that delivery with the new answer.
Pause and choose Story Book to return to your letters. Each chapter
keeps its own moves and best score. The star opens your final letter.
The other seven campaigns keep their own island and outfit progress.

Click World Map on the title screen, or press M from the menu, pause
screen or a map route receipt. Pick any island to see what your mail
has changed. Arrows explore, Enter travels, Q opens the route book,
Z looks back at earlier stages and Esc returns. You can tap the
islands and buttons directly. On a controller use Y, D-pad, A, LB,
X and B. Each island changes after one, half and all its deliveries.

Try tapping the penguin on the title screen. During a route, watch
where each letter goes when you collect it. You can switch on reduced
motion in Settings.

Choose Pocket Coast and Start Route. Skate right, press Space or tap
Swap, then skate right and up. The bottom strip is in your bag. Swap it
with a row marked by a zip. You stay in the same spot, so make sure
the tile under the marker is solid. You can also tap the bottom strip.

In Roaming Quay you can pack the mailbox itself. In Purl Inlet anything
you pack flips left to right. Check the lower preview before you swap.

Choose Spool Swing and Start Route. Slide right, press Space or tap
Swing, then slide right again. Line up in the same row or column as the
spool. Mint dots mark possible takeoffs. The ring shows your landing.
The spool moves to the spot you jumped from. Gold turns clockwise, blue
turns counterclockwise. In Sealing Cove, swing FROM each red wax seal.

Choose Carbon Copy and Start Route. Skate right to pick up the whale
stamp. Press Space or controller A, then right to print on BOTH diamond
pads. Skate right again to deliver your letter. You can also tap a lit
arrow on the ticket. A white border marks a solid print.

Your stamp returns when you skate off both prints. A slash means the
other print still holds your stamp. In Orchid Sound, flowers and
diamonds work separately. Try printing both pairs in a single move.

Choose Stamp Drift, then Start Route. Slide right to peel the whale stamp
into your roll. Press Space, then right to unroll it across the gap.
Slide right again to deliver the letter. You can also tap a lit arrow
on the ticket. A strip fills the available gap and costs one move.
Try unrolling from a stamp to turn at sea. In Copper Keys, cover every
brass post. A post stops you and keeps its stamp for that delivery.

For Night Shift, choose Take Flight. Slide right to record a path.
Space or Send launches the bird from its perch. It carries one spark
from a lit lantern to a dark one. Gold dots show where it carries fire.
Lamps you light can supply sparks on the next flight. Light every dark
lantern, collect each letter and skate to the mailbox.

For the original flying campaign, choose Paper Wings and Take Flight.
Slide right to pick up the letter.
Press Space or click Send. The bird copies your slide from its own perch
and lays a bridge of envelopes. Slide right again to deliver the mail.

Your last one, two or three slides make a flight plan. Each new flight
replaces the old bridge. Red crosses mark tiles you will lose. Fly over
bells, follow the pinwheels and guide the mirrored birds. Pause for
How to Fly or the Flight Book. Watch Replay shows your last delivery.

Arrows / WASD / D-pad / left stick     Skate or navigate
Space / Enter / controller A           Confirm, send, unroll, swing or swap
Z / Backspace / controller X           Cancel aiming or undo a move
H / controller Y                       Hint
R / controller Back                    Restart
Esc / controller B or Start            Pause or go back
Q / E or shoulder buttons              Change region in a book

Click or tap toward a destination to skate. Right-click to undo.
Use the on-screen buttons for controls. Turn phones sideways to play.

All eight campaigns save separately. There are 180 deliveries, plus
Daily Post. Progress stays in your browser when local storage is
available. Keep the file in the same place and use the same browser.
Private windows and some browsers can limit local saves.
The main Godot game has its own saves.

Please report your device, browser, flight or route number and what
happened. Could you predict what would land under your skates?
"""

out.mkdir(exist_ok=True)
folder = out / "Floe-Post-Browser-Playtest"
folder.mkdir(exist_ok=True)
files = {"Floe Post.html": html.encode("utf8"), "START HERE.txt": guide.encode("utf8")}
archive = folder.with_suffix(".zip")
with zipfile.ZipFile(archive, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
    for name, content in files.items():
        (folder / name).write_bytes(content)
        z.writestr(name, content)
(out / "Floe Post.html").write_bytes(files["Floe Post.html"])
if max(archive.stat().st_size, sum(map(len, files.values()))) >= limit:
    raise SystemExit("Browser playtest exceeded the 20 MB limit")
print("HTML", len(files["Floe Post.html"]), "ZIP", archive.stat().st_size)
