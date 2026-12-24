import sys,json,zlib
f='places/recovery/M8_Blockout.luau'
s=open(f,encoding='utf8',newline='').read().replace('\r\n','\n')
for a,b in json.load(open(sys.argv[1],encoding='utf8')):
    assert s.count(a)==1,(s.count(a),a); s=s.replace(a,b)
open(f,'w',encoding='utf8',newline='').write(s); b=s.encode(); print(len(b),'%08x'%zlib.adler32(b))
