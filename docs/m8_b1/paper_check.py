# M8-B1 paper check (#078B): new rooms against existing shells, door states as a graph. Read-only.
# Run from the repo root with Blender's Python (needs zstandard): python.exe docs/m8_b1/paper_check.py places/UNSEALED_M8_WORKING.rbxl
import struct,sys,zstandard,itertools
dec=lambda r,u:zstandard.ZstdDecompressor().decompress(r,max_output_size=u)
exec(open('places/recovery/rbxl_script_check.py').read().split('def scripts')[0].split('import zstandard')[1])
d=open(sys.argv[1],'rb').read();i=32
def il(b,n): return [b[k]<<24|b[k+n]<<16|b[k+2*n]<<8|b[k+3*n] for k in range(n)]
def refs(b,n):
    o=[];a=0
    for v in il(b,n): a+=(v>>1)^-(v&1);o.append(a)
    return o
def fl(b,n): return [struct.unpack('>f',struct.pack('>I',(v>>1)|((v&1)<<31)))[0] for v in il(b,n)]
cls={};ids={};P={};par={}
while i<len(d):
    t=d[i:i+4];c,u=struct.unpack('<II',d[i+4:i+12]);i+=16
    r=d[i:i+(c or u)];i+=(c or u)
    b=r if not c else (dec(r,u) if r[:4]==b'\x28\xb5\x2f\xfd' else lz4(r,u))
    if t==b'INST':
        k,n=struct.unpack('<II',b[:8]);cls[k]=b[8:8+n].decode();j=8+n+1;cnt=struct.unpack('<I',b[j:j+4])[0];ids[k]=refs(b[j+4:],cnt)
    elif t==b'PROP':
        k,n=struct.unpack('<II',b[:8]);pn=b[8:8+n].decode();j=8+n
        if j>=len(b): continue
        ty=b[j];b=b[j+1:];N=len(ids[k])
        if pn=='Name' and ty==1:
            q=0
            for x in ids[k]:
                l=struct.unpack('<I',b[q:q+4])[0];P.setdefault(x,{})['Name']=b[q+4:q+4+l].decode('utf8','replace');q+=4+l
        elif pn=='size' and ty==0xe:
            v=[fl(b[4*N*m:],N) for m in range(3)]
            for q,x in enumerate(ids[k]):P.setdefault(x,{})['S']=[a[q] for a in v]
        elif pn=='CFrame' and ty==0x10:
            q=0
            for x in ids[k]:
                z=b[q];q+=1
                if z==0:q+=36
            v=[fl(b[q+4*N*m:],N) for m in range(3)]
            for m,x in enumerate(ids[k]):P.setdefault(x,{})['C']=[a[m] for a in v]
    elif t==b'PRNT':
        n=struct.unpack('<I',b[1:5])[0]
        for a,p in zip(refs(b[5:],n),refs(b[5+4*n:],n)):par[a]=p
    if t==b'END\0':break
def path(x):
    o=[]
    while x in P: o.append(P[x].get('Name','?'));x=par.get(x,-1)
    return '/'.join(reversed(o))
fac=[(path(x)[25:],P[x]) for x in P if 'S' in P[x] and path(x).startswith('Workspace/Facility/Rooms')]
f=lambda v:','.join(f'{round(a,1):g}' for a in v)
print('--corridor east wall z -53..-43')
for p,q in fac:
    X,Y,Z=q['C']
    if 4<=X<=9 and Z-q['S'][2]/2<-44 and Z+q['S'][2]/2>-52 or (4<=X<=9 and -54<Z<-42):print(p,f(q['S']),f(q['C']))
print('--cage volume, above floor');s=set()
for p,q in fac:
    X,Y,Z=q['C']
    if abs(X)<9 and 3<Z<22 and Y>-91:s.add((p,f(q['S']),f(q['C'])))
for a in sorted(s):print(*a)
# new interior boxes +2 wall margin vs existing shell parts (axis aligned)
U=dict(HornHall=(-130,-82,-140,-92,-100,-72),Adit=(-80,-63,-136,-128,-100,-90),Silent=(-102,-84,-87,-69,-100,-90),Link=(-120,-112,-92,-66,-100,-90),Lobby=(-120,-94,-66,-56,-100,-88),Workstation=(-92,-48,-66,-34,-100,-88),Stair=(-120,-94,-54,-34,-100,-28),PassA=(-46,-26,-46,-38,-100,-90),PassB=(-34,-26,-38,-1,-100,-90),PassC=(-26,-14,-9,-1,-100,-90),Archive=(26,64,-92,-44,-100,-88),ArchPass=(8,26,-51,-45,-100,-90),Culvert1=(22,63,147,153,-48,-41),Culvert2=(57,63,106,153,-48,-41),Cellar=(-119,-84,77,110,-48,-38),HornVsFlue=(-80,-72,-48,-40,-88,-28))
print('--overlaps with existing shells')
for n,(a,b_,c_,e,y0,y1) in U.items():
    for p,q in fac:
        if '/Shell/' not in p:continue
        S,C=q['S'],q['C']
        if C[0]+S[0]/2>a+.01 and C[0]-S[0]/2<b_-.01 and C[2]+S[2]/2>c_+.01 and C[2]-S[2]/2<e-.01 and C[1]+S[1]/2>y0+.01 and C[1]-S[1]/2<y1-.01:print(n,p,f(S),f(C))
for (m,a),(n,b_) in itertools.combinations(U.items(),2):
    if all(a[k]<b_[k+1]-.01 and b_[k]<a[k+1]-.01 for k in(0,2,4)):print('new-new',m,n)
area=lambda n:(U[n][1]-U[n][0])*(U[n][3]-U[n][2])
print('new underground floor',sum(area(n) for n in U if n not in('Culvert1','Culvert2','Cellar','HornVsFlue')))
# logical routes
E={('Gatehouse','Yard'):'',('Gatehouse','Generator'):'culvert',('Yard','Generator'):'',('Yard','Residence'):'',('Yard','Hut'):'',('Yard','Headworks'):'',('Generator','Headworks'):'lane',('Headworks','Mirrors'):'',('Hut','Mirrors'):'',('Residence','Hut'):'',('Residence','Workroom'):'workroom',
('Gatehouse','ROAD'):'gate',('Headworks','Landing'):'seal',('Mirrors','Lobby'):'stair',
('Landing','Corridor'):'',('Corridor','Junction'):'',('Junction','PowerRoom'):'',('PowerRoom','Tunnel'):'',('Junction','Antechamber'):'shutter',('Antechamber','Tunnel'):'',('Antechamber','Vault'):'vault',('Junction','Archive'):'records',('Tunnel','HornHall'):'gallery',('HornHall','Silent'):'',('Silent','Workstation'):'',('HornHall','Lobby'):'',('Lobby','Workstation'):'',('Workstation','Landing'):'passage'}
def reach(op,s,ban=()):
    seen={s};q=[s]
    while q:
        x=q.pop()
        for (a,b_),g in E.items():
            if g and g not in op:continue
            for u_,v in((a,b_),(b_,a)):
                if u_==x and v not in seen and v not in ban:seen.add(v);q.append(v)
    return seen
N={x for e in E for x in e}
print('S1 explore',sorted(N-reach(set(),'Gatehouse')))
print('descended, terminal off: closed =',sorted(N-reach({'culvert','lane','workroom'},'Landing')))
short={'culvert','lane','passage'};pw={'records','gallery','workroom','vault'}
for st,x,goal in(('Blackout',{'seal','shutter'},'Landing'),('Lockdown',{'seal'},'Landing'),('Venting',{'shutter','stair'},'Lobby')):
    op=short|pw|x
    print(st,'road reachable before broadcast:', 'ROAD' in reach(op,'Vault'),'| unavoidable to exit:',sorted(n for n in N-{'Vault',goal} if goal not in reach(op,'Vault',(n,))),'| to hut:',sorted(n for n in N-{'Vault','Hut'} if 'Hut' not in reach(op,'Vault',(n,))))
op=short|pw|{'gate'}
for s in('Headworks','Mirrors'):print('surface',s,'to Hut unavoidable',sorted(n for n in N-{s,'Hut'} if 'Hut' not in reach(op,s,(n,))))
print('Hut to ROAD unavoidable',sorted(n for n in N-{'Hut','ROAD'} if 'ROAD' not in reach(op,'Hut',(n,))))
