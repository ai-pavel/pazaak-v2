from pathlib import Path
import struct, itertools
root=Path(__file__).resolve().parent
exe=(root.parent/'Pazaak.exe').read_bytes()
stub=exe[-0x2600:]
width=stub[0x70e:0x746]
base=list(itertools.accumulate((1<<w for w in width),initial=0))

def decode(data,size):
    pos=0
    def bits(n):
        nonlocal pos
        p=pos>>3
        v=int.from_bytes(data[p:p+4],'big')>>(32-n-(pos&7))
        pos+=n
        return v&((1<<n)-1)
    def tree(lengths):
        nonlocal pos
        table=[]
        for n in range(1,16):
            for i,l in enumerate(lengths):
                if n==l: table.extend([(i,n)]*(1<<(15-n)))
        assert len(table)==32768
        def read():
            nonlocal pos
            i,n=table[bits(15)]
            pos+=n-15
            return i
        return read
    prev=[0]*757
    recent=[1]*3
    out=bytearray()
    while len(out)<size:
        if not bits(1):prev=[0]*757
        read=tree([bits(4) for _ in range(19)])
        a=[]
        while len(a)<757:
            x=read()
            if x<16:a.append((prev[len(a)]+x)%16)
            elif x==16:a.extend([a[-1]]*(3+bits(2)))
            elif x==17:a.extend([0]*(3+bits(3)))
            else:a.extend([0]*(11+bits(7)))
        prev=a[:757]
        main,length,low=tree(a[:721]),tree(a[721:749]),tree(a[749:757])
        while len(out)<size:
            x=main()
            if x==720:break
            if x<256:
                out.append(x)
                continue
            slot,n=divmod(x-256,8)
            n+=2
            if n==9:
                j=length()
                n+=stub[0x6d6+j]+bits(stub[0x6f2+j])
            w=width[slot]
            d=base[slot]+(bits(w) if w<3 else bits(w-3)*8+low())
            if d<3:recent[0],recent[d]=recent[d],recent[0]
            else:recent=[d-2]+recent[:2]
            assert recent[0]<=len(out)
            for _ in range(n):out.append(out[-recent[0]])
    assert len(out)==size
    return out

def unpack():
    mem=bytearray(0xc6c000)
    pe=struct.unpack_from('<I',exe,60)[0]
    for i in range(10):
        r,n,p=struct.unpack_from('<III',exe,pe+248+i*40+12)
        mem[r:r+n]=exe[p:p+n]
    for r,n in struct.iter_unpack('<II',stub[0x57c:0x59c]):
        print(hex(r),hex(n),flush=True)
        buf=decode(mem[r:],n)
        if r==4096:
            i=0
            while i<n-6:
                if buf[i] in (232,233) and buf[i+1]==13:
                    struct.pack_into('<i',buf,i+1,int.from_bytes(buf[i+2:i+5],'little')-i)
                    i+=4
                i+=1
        mem[r:r+n]=buf
    (root/'image.bin').write_bytes(mem)
    print(mem.count(b'TPF0'),mem.count(b'Borland'))
if __name__=='__main__':unpack()
