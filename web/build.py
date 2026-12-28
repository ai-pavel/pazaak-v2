from pathlib import Path
import subprocess, base64, gzip, json, zipfile,struct
here=Path(__file__).resolve().parent
root=here.parent
res=root/'Pazaak.app/Contents/Resources'
def b64(data): return base64.b64encode(data).decode()
payload={'wasm':b64(gzip.compress((here/'game.wasm').read_bytes(),compresslevel=9,mtime=0)),
         'about':(res/'About.txt').read_text()}
for f in res.glob('PZ_*.bmp'):
    png=subprocess.check_output(['magick',str(f),'png:-'])
    payload[f.stem[3:]]='data:image/png;base64,'+b64(png)
for f in res.glob('*.wav'):
    if f.stem!='mus_a_503':payload[f.stem]='data:audio/wav;base64,'+b64(f.read_bytes())
track=(root/'assets/mus_a_503.mp3').read_bytes()
if track.startswith(b'RIFF'):track=track[8+struct.unpack_from('<I',track,4)[0]:]
payload['music']='data:audio/mpeg;base64,'+b64(track)
page=(here/'page.html').read_text().replace('__RUNTIME__',(here/'runtime.js').read_text()).replace('__APP__',(here/'app.js').read_text()).replace('__ASSETS__',json.dumps(payload,ensure_ascii=False))
(root/'Pazaak.html').write_text(page)
with zipfile.ZipFile(root/'Pazaak-Web.zip','w',zipfile.ZIP_DEFLATED) as z:z.writestr('index.html',page)
