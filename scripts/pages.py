"""Stage only deployable assets; no compiler, EXE or developer profile needed."""
from pathlib import Path
from html.parser import HTMLParser
import json
import shutil
import struct

ROOT = Path(__file__).resolve().parents[1]
SITE = ROOT / '_site'
BUILT = ROOT / 'site'        # the checked-in output of v2/build.py
BASE = 'https://ai-pavel.github.io/pazaak-v2/'
COVER = 'assets/social-preview.jpg'

class Meta(HTMLParser):
    def __init__(self):
        super().__init__()
        self.tags = {}
    def handle_starttag(self, name, attrs):
        values = dict(attrs)
        if name == 'meta':
            self.tags[values.get('property',values.get('name'))] = values.get('content')

def stage():
    manifest = json.loads((BUILT/'manifest.webmanifest').read_text())
    assert manifest['start_url'] == './index.html'
    files = ['index.html','pazaak-v1/index.html','sw.js','manifest.webmanifest',COVER,
             'icon-180.png','icon-192.png','icon-512.png']
    for rel in files:
        dst=SITE/rel
        dst.parent.mkdir(parents=True,exist_ok=True)
        shutil.copyfile((ROOT if rel==COVER else BUILT)/rel,dst)
    for rel in files[:2]:
        page=(SITE/rel).read_text()
        parser=Meta()
        parser.feed(page)
        assert parser.tags['og:url']==BASE+rel.removesuffix('index.html')
        assert parser.tags['og:image']==parser.tags['twitter:image']==BASE+COVER
        assert 'WebAssembly.compile' in page and '__ASSETS__' not in page
    for icon in manifest['icons']:
        data=(SITE/icon['src']).read_bytes()
        assert '%dx%d'%struct.unpack('>II',data[16:24]) == icon['sizes']
    assert (SITE/COVER).stat().st_size < 1000000
    print('Pages ready:',', '.join(files))

if __name__ == '__main__':
    stage()
