from extract import *
units=['Mess','About','Picture','Profile','Shop','SelSV','Stat','Main']
forms={name:(root/'forms'/('Unit'+name+'.dfm')).read_text() for name in units}
events={name:set(re.findall(r'^\s*On\w+ = (\w+)',s.lower(),re.M|re.I)) for name,s in forms.items()}
names={}
group=-1
last=0
for i in range(0x66000,0x7ed00):
    if b[i+1] or b[i]!=b[i+6]+7 or not 0x460000<u(i+2)<0x47ee00:continue
    raw=b[i+7:i+b[i]]
    if not re.fullmatch(rb'[a-zA-Z_]\w+',raw):continue
    if i!=last:group+=1
    last=i+b[i]
    unit=units[group]
    name=raw.decode()
    names[u(i+2)]='TForm'+unit+'.'+name
    events[unit].discard(name.lower())
print(len(names),events,flush=True)
(root/'methods.tsv').write_text('VA\tMethod\n'+''.join(f'{a:08X}\t{n}\n' for a,n in sorted(names.items())))
strings={}
for i in range(0x66000,0x80600):
    if u(i)!=0xffffffff:continue
    n=u(i+4)
    if 0<n<4096 and b[i+8+n]==0:
        s=b[i+8:i+8+n].decode('cp1251','replace')
        strings[i+8+0x400000]=repr(s)
(root/'strings.tsv').write_text('VA\tString\n'+''.join(f'{a:08X}\t{s}\n' for a,s in strings.items()))
labels={**names,0x47abb4:'Stand',0x477ea8:'ResolveSet',0x4796a8:'OpponentTurn',0x4787f4:'BeginTurn',0x478e18:'PlayCard'}
starts=sorted({0x401000,*labels,0x47ee00})
with (root/'code.asm').open('w') as f:
    for a,z in zip(starts,starts[1:]):
        if a in labels:print('\n; '+labels[a],file=f)
        for line in listing(a,z):
            line=line.split(' <CODE+')[0]
            for addr in re.findall(r'0x[0-9a-f]{6,}',line):
                x=int(addr,16)
                if x in labels or x in strings:line+='  ; '+labels.get(x,strings.get(x))
            print(line,file=f)
