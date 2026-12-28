"""Insert a single game row into the current ai-pavel profile, using a SHA check."""
import base64
import json
import re
import subprocess
import sys

ENDPOINT = 'repos/ai-pavel/ai-pavel'
LINK = 'https://github.com/ai-pavel/pazaak-v2'
PLAY = 'https://ai-pavel.github.io/pazaak-v2/'
BADGE = f'[![Pages]({LINK}/actions/workflows/pages.yml/badge.svg)]({LINK}/actions/workflows/pages.yml)'
TITLE = f'🃏 [pazaak-v2]({LINK})'
SUMMARY = 'Pazaak · Smuggler’s Moon — classic and remastered card game'
FIELDS = {
    'project': TITLE, 'name': TITLE, 'repository': TITLE, 'repo': TITLE,
    'lang': 'Swift', 'language': 'Swift', 'stack': 'Swift / WebAssembly',
    'status': BADGE, 'ci': BADGE, 'build': BADGE, 'coverage': '—',
    'description': SUMMARY, 'demo': f'[Play]({PLAY})', 'play': f'[Play]({PLAY})',
    'link': f'[Play]({PLAY})', 'pages': f'[Play]({PLAY})'
}

def cells(line):
    return [v.strip() for v in line.strip().strip('|').split('|')]

def update(src):
    if LINK in src or PLAY in src:
        return src
    lines = src.splitlines(keepends=True)
    tables = []
    for i,line in enumerate(lines[:-1]):
        cols = [s.lower().strip('* ') for s in cells(line)]
        if not set(cols) & {'project','name','repo','repository'} or 'description' not in cols:
            continue
        if not all(re.fullmatch(r':?-+:?',c) for c in cells(lines[i+1])):
            continue
        end = i+2
        while end<len(lines) and '|' in lines[end] and len(cells(lines[end]))==len(cols):
            end += 1
        tables.append((i+2,end,cols))
    matches = [tab for tab in tables if any('sabacc-v2' in s for s in lines[tab[0]:tab[1]])] or tables
    if len(matches)!=1:
        raise ValueError('Cannot identify a unique projects table. Profile unchanged.')
    start,end,cols = matches[0]
    if set(cols)-FIELDS.keys():
        raise ValueError('Unexpected columns. Profile unchanged: '+str(cols))
    values = FIELDS.copy()
    if not set(cols)&{'play','demo','pages','link'}:
        values['description'] += f' · [Play]({PLAY})'
    at = next((j for j in range(start,end) if 'sabacc-v2' in lines[j]),end)
    # Keep alphabetic tables sorted. In curated lists, group the two card games.
    names = [(j,m[1].lower()) for j in range(start,end)
             if (m:=re.search(r'github\.com/ai-pavel/([\w.-]+)',lines[j]))]
    if len(names)>1 and [n for _,n in names]==sorted(n for _,n in names):
        at = next((j for j,n in names if n>'pazaak-v2'),end)
    eol = '\r\n' if '\r\n' in src else '\n'
    if at and not lines[at-1].endswith('\n'):
        lines[at-1]+=eol
    lines.insert(at,'| '+' | '.join(values[c] for c in cols)+' |'+eol)
    return ''.join(lines)

def main():
    doc=json.loads(subprocess.check_output(['gh','api',ENDPOINT+'/readme']))
    src=base64.b64decode(doc['content']).decode()
    new=update(src)
    if new==src:
        print('Profile already lists Pazaak.')
        return
    if '--apply' not in sys.argv:
        print(next(row for row in new.splitlines() if LINK in row))
        return
    payload={'sha':doc['sha'],'message':'List Pazaak and its two playable editions',
             'content':base64.b64encode(new.encode()).decode()}
    subprocess.run(['gh','api','--method','PUT',ENDPOINT+'/contents/'+doc['path'],
                    '--input','-','--jq','.commit.html_url'],input=json.dumps(payload).encode(),check=True)

if __name__=='__main__':
    main()
