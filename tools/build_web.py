"""Build an offline, single-file playtest using only Python's standard library."""
import base64
import json
from pathlib import Path
import zipfile
root=Path(__file__).resolve().parents[1]
web=root/'web-playtest'
def uri(path,mime):
    return 'data:'+mime+';base64,'+base64.b64encode(path.read_bytes()).decode()
routes=[json.loads(s.strip().rstrip(',')) for s in (root/'game/routes.gd').read_text().splitlines() if s.startswith('\t[')]
data={'routes':routes,'glyphs':json.loads((web/'glyphs.json').read_text()),
      'images':{p.stem:uri(p,'image/png') for p in web.glob('*.png')},
      'music':uri(root/'art/winter.ogg','audio/ogg')}
html='''<!doctype html><html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>Floe Post — Browser Playtest</title>
<style>
*{box-sizing:border-box}body{margin:0;background:#101936;color:#cbeeff;font:14px system-ui,sans-serif;display:flex;min-height:100vh;flex-direction:column;align-items:center;justify-content:center}
main{width:min(100vw,calc((100vh - 76px)*16/9),1200px);text-align:center}canvas{display:block;width:100%;aspect-ratio:16/9;image-rendering:pixelated;touch-action:manipulation}
p{margin:10px;padding:0 12px}button{background:#305083;color:#fffbe9;border:0;padding:10px 16px;border-radius:6px;cursor:pointer}
</style></head><body><main><canvas width="640" height="360" aria-label="Floe Post puzzle game"></canvas>
<p>Arrow keys / WASD to move · Z undo · H hint · R restart · Esc pause</p>
<p>Click the game to enable sound. <button id="fs">Fullscreen</button></p></main>
<script>const DATA='''+json.dumps(data,separators=(',',':'))+''';</script><script>'''+(web/'game.js').read_text()+'''
document.getElementById("fs").onclick=()=>{if(document.fullscreenElement)document.exitFullscreen?.();else document.querySelector("main").requestFullscreen?.()};</script></body></html>'''
out=root/'build';out.mkdir(exist_ok=True)
(out/'Floe Post.html').write_text(html)
guide="""FLOE POST — Browser Playtest

Extract the ZIP and double-click Floe Post.html. Use a modern browser
such as Chrome, Edge, Firefox or Safari. No installation or internet
connection is needed. Click the game to enable audio.

Arrows / WASD / gamepad to move. Enter / A to select.
Z undo, H hint, R restart, Escape pause. Click toward a destination
or use the on-screen controls. Right-click to undo.

Collect every letter and reach the red mailbox. Gold stamps unlock hats.
Progress is saved in this browser when local storage is available.
Browser privacy settings may prevent saving local files. Keep the HTML
file in the same location to retain its browser profile.

Please report your browser and OS, route number, and steps to reproduce
any bugs or confusing moments. Windows/Linux/macOS desktop builds are
available separately. This browser edition uses the same 40 campaign
routes and daily route book.
"""
with zipfile.ZipFile(out/'Floe-Post-Browser-Playtest.zip','w',zipfile.ZIP_DEFLATED,compresslevel=9) as z:
    z.write(out/'Floe Post.html','Floe Post.html')
    z.writestr('START HERE.txt',guide)
print('HTML',len(html.encode()),'ZIP',(out/'Floe-Post-Browser-Playtest.zip').stat().st_size)
