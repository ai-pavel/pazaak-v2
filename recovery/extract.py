from unpack import *
import re,collections
b=(root/'image.bin').read_bytes()
def u(i):return struct.unpack_from('<I',b,i)[0]
def resources(p=0,path=()):
    p+=0x91000
    for j in range(sum(struct.unpack_from('<HH',b,p+12))):
        a=p+16+8*j
        k,v=u(a),u(a+4)
        if k>>31:
            t=0x91000+(k&0x7fffffff)
            k=b[t+2:t+2+2*int.from_bytes(b[t:t+2],'little')].decode('utf16')
        if v>>31:yield from resources(v&0x7fffffff,path+(k,))
        else:
            t=v+0x91000
            yield path+(k,),b[u(t):u(t)+u(t+4)]
res=list(resources())
def listing(start=0x401000,end=0x47ee00):
 import tempfile,subprocess
 hdr=bytearray(exe[:1024])
 sec=u_pe=struct.unpack_from('<I',hdr,60)[0]+248
 struct.pack_into('<H',hdr,sec-242,10)
 struct.pack_into('<II',hdr,sec+16,0x7de00,1024)
 struct.pack_into('<I',hdr,sec+36,0x60000020)
 with tempfile.NamedTemporaryFile() as f:
    f.write(hdr+b[4096:0x7ee00]+exe)
    f.flush()
    return subprocess.check_output(['objdump','-D','--section=CODE','--x86-asm-syntax=intel','--no-show-raw-insn',"--start-address="+hex(start),"--stop-address="+hex(end),f.name]).decode().splitlines()[6:]

def form(data):
    pos=4
    def take(n):
        nonlocal pos
        pos+=n
        return data[pos-n:pos]
    def num(n=1,s=False):return int.from_bytes(take(n),'little',signed=s)
    def short():return take(num()).decode('cp1251')
    def quote(s):
        return re.sub(r"'(#[0-9]+)'",r"\1","'"+re.sub('[\r\n\t]',lambda m:"'#"+str(ord(m[0]))+"'",s.replace("'","''"))+"'")
    def val():
        t=num()
        if t==1:
            a=[]
            while data[pos]:a.append(val())
            take(1)
            return '('+' '.join(a)+')'
        if t in (2,3,4,19):return str(num({2:1,3:2,4:4,19:8}[t],True))
        if t==5:
            m,e=num(8),num(2)
            return str((-1 if e>>15 else 1)*m*2.**((e&32767)-16446))
        if t==6:return quote(short())
        if t==7:return short()
        if t in (8,9,13):return {8:'False',9:'True',13:'nil'}[t]
        if t==10:
            h=take(num(4)).hex().upper()
            return '{\n'+'\n'.join('      '+h[i:i+64] for i in range(0,len(h),64))+'}'
        if t==11:return '['+', '.join(iter(short,''))+']'
        if t==20:return quote(take(num(4)).decode("utf8"))
        if t==12:return quote(take(num(4)).decode('cp1251'))
        if t==18:return quote(take(num(4)*2).decode('utf-16le'))
        if t==14:
            items=[]
            while num():
                items.append('item\n'+'\n'.join(props('      '))+'\n    end')
            return '<'+'\n    '.join(items)+'>'
        raise ValueError((t,pos,data[pos-10:pos+20]))
    def props(indent):
        for key in iter(short,''):yield indent+key+' = '+val()
    def obj(indent):
        cls,name=short(),short()
        yield indent+'object '+name+': '+cls
        yield from props(indent+'  ')
        while data[pos]:yield from obj(indent+'  ')
        take(1)
        yield indent+'end'
    s='\n'.join(obj(''))+'\n'
    assert pos==len(data)
    return s

def export():
    for d in ['forms','bitmaps','resources']:(root/d).mkdir(exist_ok=True)
    for (t,k,lang),v in res:
        assert re.fullmatch(r'[\w. -]+',str(k))
        (root/'resources'/f'{t}_{k}_{lang}.bin').write_bytes(v)
        if t==2:
            n,w,h,planes,depth,mode,size,_,_,colors,_=struct.unpack_from('<IiiHHIIiiII',v)
            off=n+14+4*(colors or (1<<depth if depth<=8 else 0))
            assert off+((w*depth+31)//32)*4*abs(h)<=len(v)+14
            (root/'bitmaps'/f'{k}.bmp').write_bytes(struct.pack('<2sIII',b'BM',14+len(v),0,off)+v)
        if t==10 and v.startswith(b'TPF0'):
            name='Unit'+v[5:5+v[4]].decode()[5:]
            (root/'forms'/(name+'.dfm')).write_text(form(v),encoding='utf8')
if __name__=='__main__':export()
