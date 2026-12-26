"""Buildings and props: one mesh each instead of 8-13 pieces.
   Every vertex carries the number of its material (COLOR.a), the shader looks the rest up in a small table, so a whole
   house is a single draw. Rounded bars that are only a few centimetres thick become plain boxes, and every building gets
   a light "_far" twin which is shown from a distance and also throws the shadow.
   usage: KIT_SRC=<original world folder>/ python tools/v2/kits.py"""
import json,struct,os,sys,glob
import numpy as np
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import connected_components
from multiprocessing import Pool
OUT='game/world/'; SRC=os.environ.get('KIT_SRC',OUT)
BOOK=json.load(open(SRC+'kit_mats.json')); ALONE={'falls'}
def table():
    names=set()
    for f in glob.glob(SRC+'kit*.glb'):
        b=open(f,'rb').read(); n=struct.unpack('<I',b[12:16])[0]; names|={m['name'] for m in json.loads(b[20:20+n])['materials']}
    return sorted(names|{'sign_door'})
NAMES=table(); ID={n:i for i,n in enumerate(NAMES)}
WALLS=('plaster','ochre','cream','wallblue','brick','mudbrick','redwood','greenwood','bluewood','redwall','coralwood')
def load(p):
    b=open(p,'rb').read(); n=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+n]); d=b[28+n:]
    def acc(i):
        a=j['accessors'][i]; v=j['bufferViews'][a['bufferView']]; k={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}[a['type']]; ty={5121:np.uint8,5123:np.uint16,5125:np.uint32,5126:np.float32}[a['componentType']]
        r=np.frombuffer(d,ty,a['count']*k,v.get('byteOffset',0)+a.get('byteOffset',0)).reshape(-1,k); return r.astype(float) if ty==np.float32 else r.astype(np.int64)
    M={}
    for nd in j['nodes']:
        if 'mesh' not in nd: continue
        S=[]
        for q in j['meshes'][nd['mesh']]['primitives']:
            A=q['attributes']; P=acc(A['POSITION']); S.append((j['materials'][q['material']]['name'],P,acc(A['NORMAL']),acc(A['TEXCOORD_0']),acc(A['TEXCOORD_1']) if 'TEXCOORD_1' in A else np.zeros((len(P),2)),acc(q['indices']).reshape(-1,3)))
        M[nd['name']]=S
    return M
def boxed(P,U,V,F):
    """A bevelled bar -> its plain box, with the picture and the soft shadow laid on the same way. None if it is not a box."""
    p=P[F]; c=np.cross(p[:,1]-p[:,0],p[:,2]-p[:,0]); a=np.linalg.norm(c,axis=1); ok=a>1e-9
    if ok.sum()<12: return None
    F=F[ok]; c=c[ok]/a[ok,None]; a=a[ok]/2; big=np.argsort(-a)[:24]
    x=c[big[np.argmax([(a*(abs(c@c[i])>.999)).sum() for i in big])]]; s=abs(c@x)<.03
    if not s.any(): return None
    k=np.where(s)[0]; k=k[np.argsort(-a[k])][:24]; y=c[k[np.argmax([(a*(abs(c@c[i])>.999)).sum() for i in k])]]; y=y-x*(x@y); y/=np.linalg.norm(y); z=np.cross(x,y); R=np.stack([x,y,z])
    q=P[np.unique(F)]@R.T; lo,hi=q.min(0),q.max(0); e=np.maximum(hi-lo,1e-5); area=2*(e[0]*e[1]+e[1]*e[2]+e[0]*e[2]); n=c@R.T
    if (a*(abs(n).max(1)>.99)).sum()<.62*area or not .8<a.sum()/area<1.06: return None
    pp,nn,uu,vv,ff=[],[],[],[],[]
    for ax in range(3):
        for sg in(-1,1):
            f=(n[:,ax]*sg)>.985
            if not f.any(): continue
            o=[(ax+1)%3,(ax+2)%3]; vi=np.unique(F[f]); B=np.c_[(P[vi]@R.T)[:,o],np.ones(len(vi))]
            C=np.array([[lo[o[0]],lo[o[1]]],[hi[o[0]],lo[o[1]]],[hi[o[0]],hi[o[1]]],[lo[o[0]],hi[o[1]]]]); L=np.zeros((4,3)); L[:,o]=C; L[:,ax]=hi[ax] if sg>0 else lo[ax]
            fit=lambda T:np.c_[C,np.ones(4)]@np.linalg.lstsq(B,T[vi],rcond=None)[0]
            v2=np.clip(fit(V),V[vi].min(0)-.004,V[vi].max(0)+.004); m=len(pp)*4; pp.append(L@R); nn.append(np.tile(R[ax]*sg,(4,1))); uu.append(fit(U)); vv.append(v2); ff.append(np.array([[0,1,2],[0,2,3]] if sg>0 else [[0,2,1],[0,3,2]])+m)
    return np.concatenate(pp),np.concatenate(nn),np.concatenate(uu),np.concatenate(vv),np.concatenate(ff),e
def heliconia():
    """Thin green stems, each with two rows of red and orange bracts."""
    out={}
    def tri(mn,a,b,c):
        n=np.cross(b-a,c-a); n/=max(np.linalg.norm(n),1e-9); L=out.setdefault(mn,([],[],[],[])); k=len(L[0]); L[0].extend([a,b,c]); L[1].extend([n]*3); L[2].extend([(0,0),(1,0),(.5,1)]); L[3].append((k,k+1,k+2))
    def spike(mn,a,b,r):
        d=(b-a)/np.linalg.norm(b-a); s=np.cross(d,[.1,0,1.]); s/=np.linalg.norm(s); u=np.cross(d,s); m=a+(b-a)*.35; g=[m+r*(np.cos(t)*s+np.sin(t)*u) for t in np.arange(4)*np.pi/2]
        for i in range(4): tri(mn,a,g[(i+1)%4],g[i]); tri(mn,g[i],g[(i+1)%4],b)
    for j,(x,z,h) in enumerate(((0,0,1.55),(.42,.28,1.25),(-.36,-.24,1.38))):
        foot=np.array([x,0.,z]); top=np.array([x+.16,h,z+.05]); g=[np.array([np.cos(t)*.022,0,np.sin(t)*.022]) for t in np.arange(4)*np.pi/2]
        for i in range(4): p,q=g[i],g[(i+1)%4]; tri('greeniron',foot+p,top+p*.5,foot+q); tri('greeniron',foot+q,top+p*.5,top+q*.5)
        for k in range(7): a=foot+(top-foot)*(.52+.075*k); w=(1 if k%2 else -1)*(.34-.030*k); q=j*1.1; spike('fruitr' if k%3 else 'fruito',a,a+np.array([np.cos(q)*w,.15+.012*k,np.sin(q)*w]),.040-.003*k)
    # broad arching leaves from the foot of every stem, folded along the middle and seen from both sides
    for j,(x,z,h) in enumerate(((0,0,1.),(.42,.28,.82),(-.36,-.24,.9))):
        for k in range(4):
            t=k*np.pi/2+j*.7+.3; d=np.array([np.cos(t),0,np.sin(t)]); s=np.array([-d[2],0,d[0]]); ln=h*(.95 if k%2 else .78); prev=None
            for q in range(6):
                f=q/5; mid=np.array([x,0,z])+d*(.03+ln*.62*f**1.25)+np.array([0,ln*(1.25*f-.62*f*f*f),0]); w=.145*h*(max(0,np.sin(np.pi*min(1,.06+f*.94)))**.7)*(1 if f>.12 else .35)
                now=(mid-s*w+np.array([0,.055*h*(w>0.02),0]),mid,mid+s*w+np.array([0,.055*h*(w>0.02),0]))
                if prev:
                    for u in (0,1):
                        for A,B,C in ((prev[u],now[u],prev[u+1]),(prev[u+1],now[u],now[u+1])): tri('turf',A,B,C); tri('turf',A,C,B)
                prev=now
    return [(mn,np.array(L[0]),np.array(L[1]),np.array(L[2],float),np.zeros((len(L[0]),2)),np.array(L[3])) for mn,L in out.items()]
def one(name,S):
    if name=='helico': S=heliconia()
    near,far,alone=[],[],[]; before=0
    for mn,P,N,U,V,F in S:
        before+=len(F)
        if mn in ALONE: alone.append((mn,P,N,U,V,F)); continue
        if name=='houseA' and mn=='sign_hotel': mn='sign_door'
        if mn not in ID: raise SystemExit('unknown material '+mn)
        i=ID[mn]; _,w=np.unique(np.round(P,4),axis=0,return_inverse=True); w=w.ravel(); g=w[F]; k=w.max()+1
        lab=connected_components(coo_matrix((np.ones(len(F)*2),(np.r_[g[:,0],g[:,1]],np.r_[g[:,1],g[:,2]])),(k,k)),directed=False)[1][g[:,0]]
        order=np.argsort(lab,kind='stable'); cuts=np.where(np.diff(lab[order]))[0]+1; keepn,keepf=[],[]
        for part in np.split(order,cuts):
            f=F[part]; q=P[np.unique(f)]; e=np.ptp(q,axis=0); dg=np.linalg.norm(e); b=boxed(P,U,V,f) if len(f)>=24 else None
            if b is not None and np.sort(b[5])[1]<.17: near.append((i,)+b[:5])
            else: keepn.append(f)
            if mn in BOOK['glow'] and len(f)<60 or dg>=.42 and not(dg<1.1 and len(f)>140 and b is None):
                if b is not None: far.append((i,)+b[:5])
                else: keepf.append(f)
        for L,K in((near,keepn),(far,keepf)):
            if K:
                f=np.concatenate(K); u,r=np.unique(f,return_inverse=True); L.append((i,P[u],N[u],U[u],V[u],r.reshape(-1,3)))
    def join(L):
        if not L: return None
        o=0; fs=[]; 
        for q in L: fs.append(q[5]+o); o+=len(q[1])
        z=[np.concatenate([q[k] for q in L]) for k in(1,2,3,4)]; idx=np.concatenate([np.full(len(q[1]),q[0]) for q in L]); F=np.concatenate(fs)
        key=np.c_[np.round(z[0],4),np.round(z[1],2),np.round(z[2],4),np.round(z[3],4),idx]; _,a,r=np.unique(key,axis=0,return_index=True,return_inverse=True); r=r.ravel()
        return z[0][a],z[1][a],z[2][a],z[3][a],idx[a],r[F]
    n,f=join(near),join(far); return name,n,f,alone,(before,len(n[5]) if n else 0,len(f[5]) if f else 0)
def save(p,M):
    buf=bytearray(); V=[]; A=[]; mats=['uber']+sorted(ALONE); meshes=[]; nodes=[]
    def put(a,ct,ty,norm=False,mm=False,t=34962):
        while len(buf)%4: buf.append(0)
        V.append({'buffer':0,'byteOffset':len(buf),'byteLength':a.nbytes,'target':t}); buf.extend(a.tobytes()); q={'bufferView':len(V)-1,'componentType':ct,'count':len(a),'type':ty}
        if norm: q['normalized']=True
        if mm: q['min']=[float(x) for x in a.min(0)]; q['max']=[float(x) for x in a.max(0)]
        A.append(q); return len(A)-1
    def prim(P,N,U,U2,idx,F,m):
        at={'POSITION':put(P.astype(np.float32),5126,'VEC3',mm=True),'NORMAL':put((N/np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-9)).astype(np.float32),5126,'VEC3'),'TEXCOORD_0':put(U.astype(np.float32),5126,'VEC2'),'TEXCOORD_1':put(U2.astype(np.float32),5126,'VEC2'),'COLOR_0':put(np.c_[np.full((len(P),3),255),idx].astype(np.uint8),5121,'VEC4',True)}
        s=len(P)<65535; return {'attributes':at,'indices':put(F.astype(np.uint16 if s else np.uint32).ravel(),5123 if s else 5125,'SCALAR',t=34963),'material':m}
    for name,n,f,al,_ in M:
        pr=([prim(*n,0)] if n else [])+[prim(P,N,U,W,np.zeros(len(P)),F,mats.index(mn)) for mn,P,N,U,W,F in al]; nodes.append({'name':name,'mesh':len(meshes)}); meshes.append({'name':name,'primitives':pr})
        if f and not 'items' in p: nodes.append({'name':name+'_far','mesh':len(meshes)}); meshes.append({'name':name+'_far','primitives':[prim(*f,0)]})
    o={'asset':{'version':'2.0'},'scene':0,'scenes':[{'nodes':list(range(len(nodes)))}],'nodes':nodes,'meshes':meshes,'materials':[{'name':m} for m in mats],'accessors':A,'bufferViews':V,'buffers':[{'byteLength':len(buf)}]}
    t=json.dumps(o,separators=(',',':')).encode(); t+=b' '*(-len(t)%4); buf.extend(b'\0'*(-len(buf)%4)); open(p,'wb').write(struct.pack('<4sII',b'glTF',2,28+len(t)+len(buf))+struct.pack('<I4s',len(t),b'JSON')+t+struct.pack('<I4s',len(buf),b'BIN\0')+bytes(buf))
def work(f):
    n=os.path.basename(f); M=[one(k,s) for k,s in load(f).items()]; save(OUT+n,M); t=np.array([m[4] for m in M]).sum(0); return n,t,os.path.getsize(f)//1000,os.path.getsize(OUT+n)//1000,sorted([(m[4],m[0]) for m in M],reverse=True)[:3],{m[0]:sorted(set(int(x) for g in m[1:3] if g for x in np.unique(g[4]))) for m in M}
if __name__=='__main__':
    rows=[]
    for n in NAMES:
        g=BOOK['glow'].get(n)
        if g: rows.append([n,g[0],g[1],1 if g[3]=='n' else (3 if n in('portal','rune') else 2),g[2],g[1] if g[3]=='a' or n in('glowshroom','glowlanternr') else 'ffb85c',0])
        else: l=BOOK['plain'].get(n,[n,'ffffff']); rows.append([n,l[0],l[1],0,0,'000000',int(any(w in n for w in WALLS))])
    json.dump(rows,open(OUT+'kit_table.json','w'),separators=(',',':')); assert len(rows)<256
    with Pool(6) as p:
        uses={}
        for r in p.imap_unordered(work,sorted(glob.glob(SRC+'kit*.glb'))): uses.update(r[5]); print(r[0],'tris %d -> near %d far %d'%tuple(r[1]),'%d -> %d kB'%r[2:4],r[4])
    json.dump(dict(sorted(uses.items())),open(OUT+'kit_uses.json','w'),separators=(',',':'))
