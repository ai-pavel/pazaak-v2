"""Build a portable, two-edition static site without network requests."""
import base64
import gzip
import hashlib
import json
from pathlib import Path
import shutil
import subprocess
import zipfile

here = Path(__file__).resolve().parent
root = here.parent
site = root / '_site'
out = root / 'site'         # the checked-in site that Pages publishes
res = root / 'Pazaak.app/Contents/Resources'
art = root / 'recovery/bitmaps'

def encode(data):
    return base64.b64encode(data).decode('ascii')

def uri(path, mime):
    return f'data:{mime};base64,' + encode(path.read_bytes())

payload = {
    'wasm': encode(gzip.compress((root/'web/game.wasm').read_bytes(), mtime=0)),
    'scene': uri(here/'assets/lounge-cold.png', 'image/png'),
    'music': uri(here/"assets/Smuggler's Moon.mp3", 'audio/mpeg'),
}
for f in res.glob('PZ_*.bmp'):
    if f.stem != 'PZ_BG_MENU':
        png = subprocess.check_output(['magick',str(f),'-strip','png:-'])
        payload[f.stem[3:]] = 'data:image/png;base64,' + encode(png)
for f in res.glob('*.wav'):
    if f.stem != 'mus_a_503':
        payload[f.stem] = uri(f, 'audio/wav')
for f in [*art.glob('NPC_*.bmp'), art/'PLR_AVAT_01.bmp']:
    key = f.stem[4:] if f.stem.startswith('NPC_') else 'PLAYER'
    png = subprocess.check_output(['magick',str(f),'-strip','png:-'])
    payload[key] = 'data:image/png;base64,' + encode(png)

def read(name):
    return (here/name).read_text(encoding='utf8')

page = (read('page.html').replace('__STYLE__',read('style.css'))
        .replace('__APP__',read('icons.js')+'\n'+read('app.js'))
        .replace('__RUNTIME__',read('../web/runtime.js'))
        .replace('__ASSETS__',json.dumps(payload,ensure_ascii=False)))
(out/'index.html').write_text(page,encoding='utf8')
classic = out/'pazaak-v1/index.html'
classic.parent.mkdir(exist_ok=True)
original = read('../Pazaak.html')
assert '<nav>' in original
classic.write_text(original.replace('<nav>', '<nav data-return="../index.html">',1),encoding='utf8')
(site/'pazaak-v1').mkdir(parents=True,exist_ok=True)
pwa = ['manifest.webmanifest']
shutil.copyfile(here/'manifest.webmanifest',out/'manifest.webmanifest')
for size in (180,192,512):
    name = f'icon-{size}.png'
    subprocess.run(['magick','MSVG:'+str(here/'icon.svg'),'-resize',f'{size}x{size}',
                    '-strip','PNG24:'+str(out/name)],check=True)
    pwa.append(name)
revision = hashlib.sha256(page.encode('utf8'))
for name in pwa:
    revision.update((out/name).read_bytes())
worker = read('sw.js').replace('__REVISION__',revision.hexdigest()[:20])
(out/'sw.js').write_text(worker,encoding='utf8')
(site/'assets').mkdir(exist_ok=True)
with zipfile.ZipFile(root/'Pazaak-V2.zip','w',zipfile.ZIP_DEFLATED) as archive:
    for rel in ['index.html','pazaak-v1/index.html','sw.js','assets/social-preview.jpg',*pwa]:
        shutil.copyfile((root if rel.startswith('assets/') else out)/rel,site/rel)
        archive.write(site/rel,rel)
