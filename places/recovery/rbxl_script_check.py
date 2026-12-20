# reads script sources out of .rbxl (binary) and compares with repo; identity recipe M7_HANDOFF s2
import struct,sys,zlib,os,re
import zstandard
def lz4(b,n):
    o=bytearray();i=0
    while i<len(b):
        t=b[i];i+=1;l=t>>4
        if l==15:
            while 1:
                c=b[i];i+=1;l+=c
                if c!=255:break
        o+=b[i:i+l];i+=l
        if i>=len(b):break
        off=b[i]|b[i+1]<<8;i+=2;m=t&15
        if m==15:
            while 1:
                c=b[i];i+=1;m+=c
                if c!=255:break
        for _ in range(m+4):o.append(o[-off])
    return bytes(o)
def scripts(p):
    d=open(p,'rb').read();i=32;names={};src={};cls={}
    while i<len(d):
        t=d[i:i+4];c,u=struct.unpack('<II',d[i+4:i+12]);i+=16
        r=d[i:i+(c or u)];i+=(c or u)
        b=r if not c else (zstandard.ZstdDecompressor().decompress(r,max_output_size=u) if r[:4]==b'\x28\xb5\x2f\xfd' else lz4(r,u))
        if t==b'INST':
            k=struct.unpack('<I',b[:4])[0];n=struct.unpack('<I',b[4:8])[0];cls[k]=b[8:8+n].decode()
        if t==b'PROP':
            k=struct.unpack('<I',b[:4])[0]
            if 'Script' not in cls.get(k,''):continue
            n=struct.unpack('<I',b[4:8])[0];pn=b[8:8+n].decode();j=8+n
            if pn in('Name','Source') and b[j]==1:
                j+=1;v=[]
                while j<len(b):
                    n=struct.unpack('<I',b[j:j+4])[0];v.append(b[j+4:j+4+n]);j+=4+n
                (names if pn=='Name' else src)[k]=v
        if t==b'END\0':break
    return [(names[k][q].decode(),src[k][q].replace(b'\r\n',b'\n'),cls[k]) for k in src for q in range(len(src[k]))]
rep=[];lines=[]
for root in('src','tests'):
    for dp,_,fs in os.walk(root):
        for f in fs:
            if f.endswith('.luau'):
                q=os.path.join(dp,f).replace('\\','/');b=open(q,'rb').read().replace(b'\r\n',b'\n')
                base=re.sub(r'(\.server|\.client)?\.luau$','',q)
                rep.append((base.split('/')[-1],b));lines.append(f'{base} {len(b)}:{zlib.adler32(b):08x}')
t='\n'.join(sorted(lines)).encode();print('repo',len(lines),f'{len(t)}:{zlib.adler32(t):08x}')
for p in sys.argv[1:]:
    s=scripts(p);A=sorted((n,b) for n,b,_ in s);B=sorted(rep);
    extra=[n for n,b in A if (n,b) not in B];miss=[n for n,b in B if (n,b) not in A]
    print(os.path.basename(p),len(s),'match' if not extra and not miss else f'extra {extra} missing {miss}')
