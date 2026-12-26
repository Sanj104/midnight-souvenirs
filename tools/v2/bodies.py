"""Rebuilds every character below the neck: real clothes, shoes and hands instead of paint on skin.
Faces, hair, hats and villain armour are kept from the existing models. One material and one draw per person.
usage: python tools/v2/bodies.py [name,name...]      (run from the project root; needs numpy, opencv)"""
import json,struct,math,sys,os,re,glob
import numpy as np,cv2
ROOT=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); HUM=ROOT+'/game/world/hum/'; SRC=os.environ.get('HUM_SRC',HUM)
BONES=['hip','torso','head','uarmF','farmF','uarmB','farmB','thighF','shinF','footF','thighB','shinB','footB']; BI={b:i for i,b in enumerate(BONES)}
C=lambda h:np.array([int(h[i:i+2],16) for i in(0,2,4)],float)/255
SM=lambda a,b,x:(lambda k:k*k*(3-2*k))(np.clip((np.asarray(x,float)-a)/(b-a),0,1)); ip=np.interp; TAU=2*math.pi
# ------------------------------------------------------------------ who wears what: read from the old tools
def specs():
    t=open(ROOT+'/tools/hum/people.py',encoding='utf8').read(); g={'dict':dict}
    exec(t[t.index('kid={'):t.index("if __name__")],g); P=g['P']
    for v in P.values(): v['person']=1
    m=open(ROOT+'/tools/hum/mons.py',encoding='utf8').read(); m=m[m.index('M={}'):m.index('# ---- animals')]
    v=open(ROOT+'/tools/hum/villains.py',encoding='utf8').read(); v=v[v.index('cap=lambda'):v.index("if __name__")]
    v=re.sub(r"src=open\(.*?exec\(src\)","exec(MSRC)",v,flags=re.S); v=re.sub(r"open\('/home/claude/MidnightSouvenirs/scripts/hero3d.gd'\)","open(H3,encoding='utf8')",v)
    g2=dict(g); g2.update(np=np,re=re,MSRC=m,H3=ROOT+'/game/scripts/hero3d.gd'); exec(v,g2)
    P=dict(P); P.update(g2['V']); return P
# ------------------------------------------------------------------ reading and writing models
def load(p):
    b=open(p,'rb').read(); n=struct.unpack('<I',b[12:16])[0]; j=json.loads(b[20:20+n]); d=b[28+n:]
    def acc(i):
        a=j['accessors'][i]; v=j['bufferViews'][a['bufferView']]; k={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4,'MAT4':16}[a['type']]; ty={5121:np.uint8,5123:np.uint16,5125:np.uint32,5126:np.float32}[a['componentType']]
        r=np.frombuffer(d,ty,a['count']*k,v.get('byteOffset',0)+a.get('byteOffset',0)).reshape(-1,k)
        return r.astype(float)/np.iinfo(ty).max if a.get('normalized') else r
    S={}
    for q in j['meshes'][0]['primitives']:
        A=q['attributes']; J=acc(A['JOINTS_0']).astype(int); Wt=acc(A['WEIGHTS_0']); order=[j['nodes'][x]['name'] for x in j['skins'][0]['joints']]
        W=np.zeros((len(J),13)); 
        for k in range(4): np.add.at(W,(np.arange(len(J)),[BI[order[x]] for x in J[:,k]]),Wt[:,k])
        S[j['materials'][q['material']]['name']]=dict(P=acc(A['POSITION']).astype(float),N=acc(A['NORMAL']).astype(float),U=acc(A['TEXCOORD_0']).astype(float),C=np.c_[acc(A['COLOR_0']),np.ones(len(J))][:,:4] if 'COLOR_0' in A else np.ones((len(J),4)),W=W,F=acc(q['indices']).reshape(-1,3).astype(int))
    return j,acc(j['skins'][0]['inverseBindMatrices']),S
def save(p,j,ibm,surf):   # surf: {material: dict(P,N,U,U2,C,W,F)}
    buf=bytearray(); V=[]; A=[]
    def put(a,ct,ty,norm=False,mm=False,target=None):
        while len(buf)%4: buf.append(0)
        v={'buffer':0,'byteOffset':len(buf),'byteLength':a.nbytes}; 
        if target: v['target']=target
        buf.extend(a.tobytes()); V.append(v); q={'bufferView':len(V)-1,'componentType':ct,'count':len(a),'type':ty}
        if norm: q['normalized']=True
        if mm: q['min']=[float(x) for x in a.min(0)]; q['max']=[float(x) for x in a.max(0)]
        A.append(q); return len(A)-1
    order=[j['nodes'][x]['name'] for x in j['skins'][0]['joints']]; pr=[]; mats=[]
    for name,s in surf.items():
        W=s['W'][:,[BI[b] for b in order]]; k=np.argsort(-W,1)[:,:4]; w=np.take_along_axis(W,k,1); w/=np.maximum(w.sum(1,keepdims=True),1e-9); wi=np.round(w*255).astype(int); wi[:,0]+=255-wi.sum(1)
        at={'POSITION':put(s['P'].astype(np.float32),5126,'VEC3',mm=True,target=34962),'NORMAL':put(s['N'].astype(np.float32),5126,'VEC3',target=34962),'TEXCOORD_0':put(s['U'].astype(np.float32),5126,'VEC2',target=34962),'TEXCOORD_1':put(s['U2'].astype(np.float32),5126,'VEC2',target=34962),
            'COLOR_0':put(np.round(np.clip(s['C'],0,1)*255).astype(np.uint8),5121,'VEC4',True,target=34962),'JOINTS_0':put(k.astype(np.uint8),5121,'VEC4',target=34962),'WEIGHTS_0':put(wi.astype(np.uint8),5121,'VEC4',True,target=34962)}
        pr.append({'attributes':at,'indices':put(s['F'].astype(np.uint16 if len(s['P'])<65535 else np.uint32).ravel(),5123 if len(s['P'])<65535 else 5125,'SCALAR',target=34963),'material':len(mats)}); mats.append({'name':name,'pbrMetallicRoughness':{'baseColorFactor':[1,1,1,1]}})
    sk=dict(j['skins'][0]); sk['inverseBindMatrices']=put(ibm.astype(np.float32),5126,'MAT4'); o={k:j[k] for k in('asset','scene','scenes','nodes') if k in j}; o.update(meshes=[{'name':'body','primitives':pr}],skins=[sk],materials=mats,accessors=A,bufferViews=V,buffers=[{'byteLength':len(buf)}])
    t=json.dumps(o,separators=(',',':')).encode(); t+=b' '*(-len(t)%4); buf.extend(b'\0'*(-len(buf)%4)); open(p,'wb').write(struct.pack('<4sII',b'glTF',2,28+len(t)+len(buf))+struct.pack('<I4s',len(t),b'JSON')+t+struct.pack('<I4s',len(buf),b'BIN\0')+bytes(buf))
# ------------------------------------------------------------------ a little modelling kit
SKIN,CLOTH,HAIR,HARD=.0,.34,.67,1.
def wt(**k): w=np.zeros(13); [w.__setitem__(BI[a],b) for a,b in k.items()]; return w/w.sum()
class Mesh:
    def __init__(s): s.p=[];s.f=[];s.n=0
    def add(s,P,N,U,Col,W,F,kind=CLOTH,ao=1.,line=1.):
        n=len(P); Col=np.broadcast_to(np.asarray(Col,float),(n,3)); s.p.append((np.asarray(P,float),np.asarray(N,float),np.broadcast_to(np.asarray(U,float),(n,2)),Col,np.broadcast_to(np.asarray(W,float),(n,13)),np.full(n,kind),np.broadcast_to(np.asarray(ao,float),(n,)),np.full(n,line))); s.f.append(np.asarray(F,int).reshape(-1,3)+s.n); s.n+=n
    def out(s):
        z=[np.concatenate([q[i] for q in s.p]) for i in range(8)]; return dict(P=z[0],N=z[1],U=z[2],C=np.c_[z[3],z[7]],W=z[4],U2=np.c_[z[5],z[6]],F=np.concatenate(s.f))
def grid(n,m,wrap): 
    F=[]
    for i in range(n-1):
        for j in range(m if wrap else m-1): a,b,c,d=i*m+j,i*m+(j+1)%m,(i+1)*m+(j+1)%m,(i+1)*m+j; F+=[[a,b,c],[a,c,d]]
    return np.array(F)
def norms(P,F,weld=True):
    k=np.round(P*20000).astype(np.int64); _,inv=np.unique(k,axis=0,return_inverse=True); inv=inv.ravel(); fn=np.cross(P[F[:,1]]-P[F[:,0]],P[F[:,2]]-P[F[:,0]]); a=np.zeros((inv.max()+1,3)); [np.add.at(a,inv[F[:,i]],fn) for i in range(3)]; N=a[inv]; return N/np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-12)
def sheet(M,R,col,W,U=(0,0),kind=CLOTH,ao=1.,wrap=True,cap0=False,cap1=False,flip=False,line=1.):
    """R[n][m][3]: rows of points. Closed rows get a doubled seam so that textures can wrap."""
    R=np.asarray(R,float); n,m=R.shape[:2]
    ex=lambda a,k:None if a is None else np.asarray(a,float)
    col=np.broadcast_to(np.asarray(col,float) if np.ndim(col)!=2 else np.asarray(col,float)[:,None,:],(n,m,3)); W=np.asarray(W,float); W=np.broadcast_to(W if W.ndim==1 else (W[:,None,:] if W.ndim==2 else W),(n,m,13)); ao=np.broadcast_to(np.asarray(ao,float)[:,None] if np.ndim(ao)==1 else np.asarray(ao,float),(n,m)); U=np.asarray(U,float); hasu=U.ndim==3
    if wrap:
        j=np.r_[np.arange(m),0]; R=R[:,j]; col=col[:,j]; W=W[:,j]; ao=ao[:,j]; m+=1
        if hasu and U.shape[1]!=m: raise ValueError('uv rows need the seam column')
    U=np.broadcast_to(U,(n,m,2)); F=grid(n,m,False); P=R.reshape(-1,3); X=[(P,U.reshape(-1,2),col.reshape(-1,3),W.reshape(-1,13),ao.reshape(-1))]; k=n*m
    for on,row,rev in((cap0,0,False),(cap1,n-1,True)):
        if on: X.append((R[row,:].mean(0)[None],U[row,:1],col[row,:1],W[row,:1],ao[row,:1])); r=row*m+np.arange(m); f=np.stack([np.full(m-1,k),r[1:],r[:-1]],-1); F=np.concatenate([F,f[:,::-1] if rev else f]); k+=1
    P,U,col,W,ao=[np.concatenate([q[i] for q in X]) for i in range(5)]
    if flip: F=F[:,::-1]
    M.add(P,norms(P,F),U,col,W,F,kind,ao,line)
def ring(c,a,b,e=1.,K=16,mod=None,ph=0.):   # a closed outline round c spanned by a and b, e<1 = squarer; runs so that faces look outward when rows go up
    t=ph-np.arange(K)/K*TAU; f=lambda v:np.sign(v)*np.abs(v)**e; r=1. if mod is None else mod(-t); r=np.broadcast_to(r,(K,)); return np.asarray(c)+(f(np.cos(t))*r)[:,None]*np.asarray(a)+(f(np.sin(t))*r)[:,None]*np.asarray(b)
def ball(M,c,r,col,W,K=10,L=7,kind=CLOTH,e=1.,U=(0,0),ao=1.,R=None):
    r=np.broadcast_to(np.asarray(r,float),(3,)); R=np.eye(3) if R is None else R; rows=[]
    for i in range(L):
        t=math.pi*(i+.0)/(L-1); s=max(math.sin(t),.002)**e; y=-math.copysign(abs(math.cos(t))**e,math.cos(t)); rows.append(np.array([0,y*r[1],0])+ring([0,0,0],[r[0]*s,0,0],[0,0,r[2]*s],e,K))
    sheet(M,np.array(rows)@R.T+np.asarray(c),col,W,U,kind,ao)
def tube(M,pts,rad,col,W,K=10,kind=CLOTH,U=(0,0),ao=1.,caps=(True,True),e=1.,flat=1.,ref=(1,0,0)):
    pts=np.asarray(pts,float); T=np.gradient(pts,axis=0); T/=np.linalg.norm(T,axis=1,keepdims=True); rad=np.broadcast_to(np.asarray(rad,float),(len(pts),)); rows=[]
    for p,t,r in zip(pts,T,rad):
        a=np.asarray(ref,float); a=a-t*(a@t); a/=np.linalg.norm(a); b=np.cross(a,t); rows.append(ring(p,a*r,b*r*flat,e,K))
    sheet(M,rows,col,W,U,kind,ao,cap0=caps[0],cap1=caps[1])
def noise(P,f,s=0):
    P=np.asarray(P)*f+s*7.31; I=np.floor(P).astype(np.int64); t=P-I; t=t*t*(3-2*t); r=0
    for k in range(8):
        o=np.array([k&1,k>>1&1,k>>2&1]); J=(I+o)&1023; h=(J[...,0]*73856093^J[...,1]*19349663^J[...,2]*83492791)%100003/100003.; r=r+h*np.prod(np.where(o,t,1-t),-1)
    return r
# ------------------------------------------------------------------ cloth painting (a small picture beside the face)
S_=lambda s:dict(torso=(1.,1.5,0.,.5),skirt=(1.,1.5,.5,.75),sleeve=(1.,1.25,.75,1.),leg=(1.25,1.5,.75,.95),white=(1.25,1.5,.96,1.))[s]
def uv(reg,u,v): x0,x1,y0,y1=S_(reg); m=.006; u,v=np.broadcast_arrays(np.asarray(u,float),np.asarray(v,float)); return np.stack([(x0+m+(x1-x0-2*m)*u)/1.5,y0+m+(y1-y0-2*m)*(1-v)],-1)   # v=1 is the top of the cloth; gltf counts v downwards
WHITE=uv('white',.5,.5)
def cloth(w,h,W,H,col,pat,seed,round_=False):   # w,h pixels for a piece W by H metres
    y,x=np.mgrid[0:h,0:w]; X=(x+.5)/w*W; Y=(1-(y+.5)/h)*H; base=np.broadcast_to(C(col),(h,w,3)).copy()
    if pat:
        t,c2=pat[0],C(pat[1]); n=lambda d:max(1,round(W/d))   # whole repeats, so the seam never shows
        a=pat[2] if len(pat)>2 else .05; fx=X/W*n(a)%1; fy=Y/a%1; off=.5*(np.floor(Y/a)%2); gx=(X/W*n(a)+off)%1-.5; gy=fy-.5; px=W/w/a; ed=lambda d:np.clip(.5-d/(1.5*px),0,1)
        if t=='stripe': m=ed(np.abs(fy-.5)-.25)
        elif t=='vert': m=ed(np.abs(fx-.5)-.25)*.8
        elif t=='check': m=((ed(np.abs(fy-.5)-.25)+ed(np.abs(fx-.5)-.25))/2)*.8
        elif t=='dots': m=ed(np.hypot(gx,gy)-.22)
        elif t=='flower': q=np.arctan2(gx,gy); r=np.hypot(gx,gy); m=ed(r-(.24+.11*np.cos(q*5))); base=base*(1-m[...,None])+c2*m[...,None]; m=ed(r-.09); c2=np.clip(C(col)*.55+np.array([.42,.30,.02]),0,1)
        elif t=='border': m=np.maximum(ed(np.abs(fy-.12)-.07),np.maximum(ed(np.abs(fy-.62)-.03),ed(np.abs((fx*2)%1-.5)+np.abs((fy-.38)*2.6)-.30)))
        elif t=='tri': m=ed(np.abs(fx-.5)*1.2+.15-fy)
        elif t=='denim': base=base*(.86+.24*noise(np.stack([X*900,Y*260,X*0],-1),1,3))[...,None]; m=np.zeros((h,w))
        else: m=np.zeros((h,w))
        base=base*(1-m[...,None])+c2*m[...,None]
    th=X/W*TAU; f=noise(np.stack([np.cos(th)*2.2,Y*7,np.sin(th)*2.2],-1),1.,seed)*.6+noise(np.stack([np.cos(th)*5,Y*15,np.sin(th)*5],-1),1.,seed+3)*.4; base=base*(.90+.20*f)[...,None]   # soft folds
    return base,X,Y
def paint(p,S,face,TW,TH,sleevew,sk):
    A=np.ones((S,S+S//2,3)); A[:,:S]=face
    def lay(reg,im): x0,x1,y0,y1=[int(round(v*S)) for v in S_(reg)]; A[y0:y1,x0:x1]=cv2.resize(im,(x1-x0,y1-y0),interpolation=cv2.INTER_AREA)
    w=h=S//2
    a,X,Y=cloth(w,h,TW,TH,p['top'],p.get('tpat'),p['seed']); Z=X-TW/2   # Z=0 is the middle of the chest
    px=TW/w; ed=lambda d:np.clip(.5-d/(2*px),0,1)[...,None]; put=lambda im,m,c:im*(1-m)+np.asarray(c)*m
    top=C(p['top'])
    if p.get('emblem'): cy=TH*.66; m=np.minimum(ed(np.hypot(Y-cy,Z)-.036),1-ed(np.hypot(Y-cy-.008,Z-.016)-.030)); a=put(a,m,C(p['emblem'])); m=ed(np.hypot(Y-cy-.012,Z-.022)-.006); a=put(a,m,C(p['emblem']))
    if p.get('buttons') and 'jacket' not in p: a=put(a,ed(np.abs(Z)-.0016)*.6,top*.55); d=np.hypot(((Y-.03)/.062%1-.5)*.062,Z-.012); a=put(a,ed(d-.0085),C(p['buttons'])); a=put(a,ed(np.abs(d-.0085)-.0012)*.7,top*.5)
    if p.get('person') and not p.get('wrap') and 'tpat' not in p and not p.get('emblem') and not p.get('buttons') and p['g']=='male': m=ed(np.maximum(np.abs(Z-TW*.105)-.030,np.abs(Y-TH*.64)-.034)); r=m-ed(np.maximum(np.abs(Z-TW*.105)-.027,np.abs(Y-TH*.64)-.031)); a=put(a,r*.55,top*.55)
    a=put(a,ed(np.abs(Y-.018)-.0012)*.45,top*.6); lay('torso',a)
    s,X,Y=cloth(S//4,S//4,sleevew,.5,p.get('jacket',p['top']),None if 'jacket' in p else p.get('tpat'),p['seed']+5); lay('sleeve',s)
    b,X,Y=cloth(S//4,S//4,.42,.8,p['bot'],p.get('bpat'),p['seed']+9); lay('leg',b)
    d=p.get('skirt')
    if d:
        k,X,Y=cloth(w,S//4,1.5,.7,d.get('c',p['top']),p.get('tpat') if d.get('c')==p['top'] else None,p['seed']+4)
        if 'spat' in d: k=put(k,np.clip(.5-(np.abs(Y/.11%1-.5)-.25)/.05,0,1)[...,None],C(d['spat']))
        if 'hem' in d: k=put(k,np.clip(.5-(Y-.075)/.006,0,1)[...,None],C(d['hem'])); k=put(k,np.clip(.5-(np.abs(Y-.095)-.005)/.006,0,1)[...,None],C(d['hem']))
        lay('skirt',k)
    return A
# ------------------------------------------------------------------ one person
def body(p,O,M,nrad,ncx,girl,kid):
    J={k:np.array(v,float) for k,v in O.items()}; yh=J['hip'][1]; yk=J['shinF'][1]; ya=J['footF'][1]; ys=J['uarmF'][1]; sw=abs(J['uarmF'][2]); yn=J['head'][1]; x0=J['uarmF'][0]*.5
    man=p.get('person',0); bulk=1.; we=p.get('we',0) if isinstance(p.get('we',0),(int,float)) else 0; age=p['age'].get('old',0) if not kid else 0
    legz=abs(J['thighF'][2]); U_=sw/.142 if kid else sw/.165; big=1. if man else np.clip(p.get('bulk',1.)**1.2,1.,1.5)
    arm=(.0355 if kid else (.041 if girl else .049))*big*(1+.35*we); lr=(.063 if kid else (.076 if girl else .080))*big*(1+.3*we); lr=min(lr,legz*.98)
    sk=np.clip(C(p['skin'])**.90*np.array([1.03,.985,.96]),0,1); top=C(p['top']); outer=C(p.get('jacket',p['top'])); shade=lambda c,k:np.clip(np.asarray(c)*k,0,1)
    # ---- the trunk: half width and half depth at every height; t=0 hips, 1 shoulders
    T_=[-.30,-.12,0,.18,.36,.55,.74,.90,1.0,1.09,1.17]
    if kid: wz=[1.10,1.08,1.02,.92,.86,.88,.92,.93,.86,.62,.42]; df=[.76,.75,.74,.72,.70,.72,.74,.68,.58,.45,.36]; db=[.78,.78,.76,.68,.62,.64,.70,.68,.58,.45,.36]
    elif girl: wz=[1.04,1.03,.98,.80,.72,.78,.88,.90,.82,.58,.36]; df=[.66,.66,.64,.58,.55,.68,.80,.66,.50,.38,.30]; db=[.78,.80,.76,.60,.52,.54,.60,.60,.52,.40,.30]
    else: wz=[1.0,.98,.93,.82,.82,.90,.98,.97,.88,.62,.38]; df=[.62,.62,.61,.58,.58,.65,.72,.66,.52,.40,.30]; db=[.66,.68,.66,.58,.56,.62,.70,.68,.56,.42,.30]
    belly=np.exp(-((np.array(T_)-.22)/.32)**2)*(we*.75+age*.18); wz=np.array(wz)+belly*.45; df=np.array(df)+belly; db=np.array(db)*1.
    dep=np.sqrt(big)
    def trunk(t): return ip(t,T_,wz)*sw,ip(t,T_,df)*sw*dep,ip(t,T_,db)*sw*dep
    span=ys-yh; tt=lambda y:(np.asarray(y,float)-yh)/span; ncy=yn-.018
    def cx(t): return ncx*SM(.55,1.15,t)+0.*np.asarray(t)
    def S(az,t,off=0.):   # a point on the trunk; az 0 = front, + = right hand side
        az,t,off=np.broadcast_arrays(*[np.asarray(q,float) for q in(az,t,off)]); w,f,b=trunk(t); c,s=np.cos(az),np.sin(az); e=.86; X=np.where(c>0,f+off,b+off)*np.sign(c)*np.abs(c)**e; Z=(w+off)*np.sign(s)*np.abs(s)**e; return np.stack([X+cx(t),yh+t*span+off*.35*SM(.85,1.1,t),Z],-1)
    def wT(t,az=None):   # weights of the trunk
        t=np.asarray(t,float); k=SM(.02,.50,t); W=np.zeros(t.shape+(13,)); W[...,BI['torso']]=k; W[...,BI['hip']]=1-k
        if az is not None: l=.42*SM(.05,-.28,t)*np.clip(.5+.5*np.cos(az),0,1); s=.5+.5*np.tanh(np.sin(az)*3); W[...,BI['hip']]-=l; W[...,BI['thighF']]+=l*s; W[...,BI['thighB']]+=l*(1-s)
        return W
    AZ=lambda K:math.pi-np.arange(K+1)/K*TAU   # seam at the back
    def coat(ts,off,K,col,reg=None,gap=None,ao=None,inner=True,kind=CLOTH,span_=None,wave=0.):
        ts=np.asarray(ts,float); rows=[];Wt=[];Uv=[]
        for i,t in enumerate(ts):
            g=0 if gap is None else gap(t); a=AZ(K) if gap is None else np.linspace(TAU-g,g,K+1)
            o=off(t) if callable(off) else off; o=o+wave*np.sin(a*7+t*5)*SM(.2,-.3,t); rows.append(S(a,t,o)); Wt.append(wT(np.full(K+1,t),a)); u=((a+math.pi)%TAU)/TAU if gap is not None else (a+math.pi)/TAU; Uv.append(uv(reg,u,(t-ts.min())/(ts.max()-ts.min())) if reg else np.broadcast_to(WHITE,(K+1,2)))
        rows=np.array(rows);Wt=np.array(Wt);Uv=np.array(Uv); A=np.ones(rows.shape[:2]) if ao is None else np.broadcast_to(np.asarray(ao)[:,None],rows.shape[:2]); cc=np.broadcast_to(np.asarray(col,float),rows.shape)
        if inner:   # folded edge at the bottom, dark inside
            r0=rows[0]; ctr=np.array([0,0,0.]); d=r0-[cx(ts[0]),r0[0,1],0]; d[:,1]=0; d/=np.linalg.norm(d,axis=1,keepdims=True)+1e-9
            e1=r0-d*.005+[0,-.004,0]; e2=r0-d*.011+[0,.030,0]; rows=np.concatenate([[e2,e1],rows]); Wt=np.concatenate([Wt[:1],Wt[:1],Wt]); Uv=np.concatenate([Uv[:1],Uv[:1],Uv]); A=np.concatenate([np.full((1,A.shape[1]),.35),np.full((1,A.shape[1]),.7),A]); cc=np.concatenate([cc[:1],cc[:1],cc])
        sheet(M,rows,cc,Wt,Uv,kind,A,wrap=False)
        if gap is not None:   # turned edges down the front
            for e,sg in((0,1),(-1,-1)): q=rows[:,e]; o_=S(np.full(len(q),0),np.clip(tt(q[:,1]),-.5,1.2),0)*0; inn=q+np.array([-.012,0,0]); sheet(M,np.stack([q,inn],0) if sg>0 else np.stack([inn,q],0),shade(col,.7),np.stack([Wt[:,e]]*2,0),WHITE,kind,.8,wrap=False,line=0.)
    def strip(path,wid,off,col,th=.007,kind=CLOTH,ends=True,cols=None):   # a band lying on the trunk: path of (az,t)
        path=np.asarray(path,float); P=S(path[:,0],path[:,1],off); e=1e-3; Nn=np.cross(S(path[:,0],path[:,1]+e,off)-P,S(path[:,0]+e,path[:,1],off)-P); Nn/=np.linalg.norm(Nn,axis=1,keepdims=True); c=P-np.stack([cx(path[:,1]),P[:,1],0*P[:,1]],-1); Nn*=np.sign((Nn*c).sum(1,keepdims=True)+1e-9); T=np.gradient(P,axis=0); T/=np.linalg.norm(T,axis=1,keepdims=True)+1e-9; B=np.cross(T,Nn); wid=np.broadcast_to(np.asarray(wid,float),(len(P),))[:,None]/2
        rows=np.stack([P-B*wid-Nn*.004,P-B*wid*.96+Nn*th*.7,P-B*wid*.6+Nn*th,P+B*wid*.6+Nn*th,P+B*wid*.96+Nn*th*.7,P+B*wid-Nn*.004],0)
        sheet(M,rows,col if cols is None else np.stack([cols]*6),np.stack([wT(path[:,1],path[:,0])]*6),WHITE,kind,np.array([.7,.95,1,1,.95,.7]),wrap=False,flip=False)
    hang=-.22 if p.get('hang') else (-.10 if not p.get('skirt') else .25); K=30 if kid else 28; tight=SM
    tops=np.r_[np.linspace(hang,.9,9),.97,1.03,1.09,1.14]
    loose=lambda t:.009+(.011 if not p.get('skirt') else -.002)*np.exp(-((t-hang)/.22)**2)
    TW=TAU*sw*.88; TH=(1.14-hang)*span
    aoT=.72+.28*SM(-.35,.0,tops-hang-.1)*1.; aoT=1-.22*np.exp(-((tops-1.1)/.08)**2)
    coat(tops,loose,K,[1,1,1],'torso',ao=aoT,inner=True,wave=.002)
    # ---- neck line
    nk=lambda f,h,g=0.:ring([ncx-.004,ncy+h,0],[nrad*f+g,-.10*nrad*f,0],[0,0,nrad*f+g],1.,20); wN=wt(torso=.9,head=.1); neckc=p.get('collar',None)
    if not p.get('wrap') and 'neck' not in p and not(p.get('hat') and p['hat'][0]=='scarf') and man:
        cc=C(neckc) if neckc else shade(outer if 'jacket' in p else top,.80 if np.mean(top)>.25 else 1.3)
        sheet(M,[nk(1.62,-.020),nk(1.60,-.004),nk(1.42,.012),nk(1.26,.014),nk(1.16,.002),nk(1.10,-.020)],cc,wN,WHITE,CLOTH,np.array([.8,1,1,1,.7,.45]))
        if neckc or p.get('buttons') or 'vest' in p:   # shirt collar points
            for s in(-1,1): q=[(s*.75,1.155),(s*.42,1.10),(s*.16,1.02)]; strip(q,[.030,.036,.012],.012,cc if neckc else shade(top,1.05),.006)
    # ---- jackets and waistcoats are a second layer, open at the front
    lay=None
    if 'jacket' in p or 'vest' in p:
        c=C(p.get('jacket',p.get('vest'))); lo=-.26 if 'jacket' in p else -.06
        if p.get('skirt') and p['skirt'].get('c')==p.get('jacket'): lo=.04
        ts=np.r_[np.linspace(lo,.9,9),.98,1.05,1.10]; gp=(lambda t:float(ip(t,[-.3,.1,.5,.8,1.0,1.12],[.42,.26,.24,.42,.62,.95]))) if 'jacket' in p else (lambda t:float(ip(t,[-.3,.1,.5,.85,1.0,1.12],[.46,.36,.38,.50,.72,1.1])))
        coat(ts,lambda t:.019+.007*np.exp(-((t-lo)/.2)**2),30,c,None,gap=gp,inner=True); trim=C(p['cuff']) if 'cuff' in p and 'jacket' in p else shade(c,.72)
        for s in(-1,1): strip([(s*(gp(t)+.05),t) for t in np.linspace(lo+.02,1.10,11)],np.r_[np.full(6,.020),.026,.032,.036,.032,.024] if 'jacket' in p else .016,.021,trim if 'jacket' in p else shade(c,1.25),.006)
        if p.get('buttons') and 'jacket' in p:
            for t in(.12,.30,.48): q=S(gp(t)+.13,t,.030); ball(M,q,(.006,.009,.009),C(p['buttons']),wT(t),8,5,HARD)
        if 'vest' in p and man:
            for s in(-1,1): strip([(s*.62,.14),(s*.88,.15),(s*1.10,.16)],.020,.024,shade(c,.75),.005)
    if p.get('wrap'):   # kimono collar, crossing left over right
        w_=C(p['wrap'])
        for s,o in((-1,.010),(1,.017)): strip([(s*1.25,1.13),(s*.95,1.10),(s*.60,1.00),(s*.30,.84),(0,.66),(-s*.32,.48),(-s*.55,.34)],.034,o,w_,.008)
    # ---- belts, sashes
    d=p.get('skirt'); beltc=p.get('belt')
    if beltc or p.get('wrap'):
        bt=C(beltc or p['wrap']); hgt=.085 if p.get('wrap') and girl else (.042 if p.get('wrap') else .030); t0=.22 if p.get('wrap') else .05; o=.020+(.012 if 'jacket' in p or 'vest' in p else 0); a=AZ(28)[:-1]
        rows=[S(a,t0+q/span,o+b) for q,b in((-hgt/2,-.012),(-hgt/2,.004),(-hgt/4,.008),(hgt/4,.008),(hgt/2,.004),(hgt/2,-.012))]; sheet(M,rows,bt,wT(t0),WHITE,CLOTH,np.array([.6,.9,1,1,.95,.7]))
        if p.get('wrap'): 
            if girl: ball(M,S(math.pi,t0+.04,.055),(.035,.058,.075),shade(bt,.9),wT(t0),12,8,CLOTH,.7); strip([(-.9,t0),(-.4,t0+.004),(0,t0),(.4,t0+.004),(.9,t0)],.014,o+.008,C(d['hem']) if d and 'hem' in d else shade(bt,.6),.006)
        else: q=S(0,t0,o+.010); ball(M,q,(.006,.020,.024),C('e2b950'),wT(t0),8,6,HARD,.6)
    # ---- arms
    sl=p['sleeve']; sl=0.02 if p.get('sleeveless') else sl
    for s,sg in(('F',1.),('B',-1.)):
        a,b,h=J['uarm'+s],J['farm'+s],J['hand'+s]; ua=np.linalg.norm(b-a); fa=np.linalg.norm(h-b); jt='uarm'+s; jf='farm'+s; a=a-[0,0,sg*arm*.20]
        def at(q): return a+(b-a)*q if q<=1 else b+(h-b)*(q-1)
        def wA(q):
            if q<.22: k=SM(-.12,.22,q); return wt(**{jt:max(k,.02),'torso':1.001-k})
            k=float(SM(.84,1.16,q)); return wt(**{jt:1.001-k,jf:max(k,1e-4)})
        rA=lambda q:float(ip(q,[0,.25,.6,.95,1.08,1.3,1.6,2.0],np.array([1.08,1.08,1.0,.90,.88,.92,.78,.62])*arm))
        qs=[q for q in(.05,.3,.6,.82,.92,1.,1.08,1.18,1.4,1.7,1.93,2.04) if q>sl-.22]
        if len(qs)>1: sheet(M,[ring(at(q),[rA(q)*(1.0 if q<1.5 else 1.08),0,0],[0,0,rA(q)*(1.0 if q<1.5 else .92)],1.,12) for q in qs[::-1]],sk,[wA(q) for q in qs[::-1]],WHITE,SKIN,1.,cap0=False)
        # sleeve
        robe=p.get('wrap') or (d and d.get('len')=='long' and p.get('person') and not girl and sl>1.7); puff=1.18 if not robe else 1.25; col=[1,1,1]; q0=[-.16,-.10,0,.12,.28]; end=sl; m=[q for q in(.45,.65,.82,.92,1.,1.08,1.18,1.4,1.62,1.8) if .30<q<end-.05]; qs=q0+m+[end-.04,end] if end>.3 else [-.16,-.08,0,max(end,.10)]
        wide=lambda q:float(ip(q,[0,1,1.5,1.9],[1,1.15,1.75,2.3])) if robe else (1+.10*float(SM(end-.45,end,q)) if end<1.4 else 1.)
        def rS(q): return (float(ip(q,[-.16,-.10,0,.12,.28],[.35,.80,1.04,1.12,1.10])) if q<.28 else 1.10)*rA(max(q,0))*puff*wide(q)/1.05+.004
        if end>.05:
            rows=[];Ww=[];ao=[];Uv=[]; K2=16
            for q in qs: c=at(max(q,0))+np.array([0,-q*ua*1.15 if q<0 else 0,-sg*(arm*.75 if q<-.12 else arm*.3 if q<0 else 0)]); r=rS(q); fold=1+.035*math.sin(q*23+sg) if q>.3 else 1; tilt=np.array([0,.55*r*sg if 0<q<.2 else 0,0]); rows.append(ring(c,[r*fold,0,0],np.array([0,0,r*fold]),1.,K2)); Ww.append(wA(max(q,-.1))); ao.append(.80 if q<.05 else 1.); Uv.append(uv('sleeve',np.arange(K2+1)/K2,1-(q+.16)/2.2))
            last=rows[-1]; c=at(end); up=(at(max(end-.2,0))-c); up/=np.linalg.norm(up)+1e-9
            for k,h_,o in((.93,-.003,.8),(.84,.02,.38)): rows.append(c+(last-c)*k+up*h_); Ww.append(Ww[-1]); ao.append(o); Uv.append(Uv[-1])
            sheet(M,rows[::-1],col,Ww[::-1],np.array(Uv[::-1]),CLOTH,np.array(ao[::-1]))
            if 'cuff' in p or (end<1.3 and man) or end>1.6:
                c2=C(p['cuff']) if 'cuff' in p else shade(outer,.78 if np.mean(outer)>.2 else 1.35); hw=.030 if 'cuff' in p else .010
                if not robe or 'cuff' in p:
                    r=rS(end)+.0035; e2=[at(end)+up*k for k in(-.004,.0,hw*.9,hw)]; sheet(M,[ring(e2[0],[r*.93,0,0],[0,0,r*.93],1.,16),ring(e2[1],[r+.001,0,0],[0,0,r+.001],1.,16),ring(e2[2],[r+.001,0,0],[0,0,r+.001],1.,16),ring(e2[3],[r-.004,0,0],[0,0,r-.004],1.,16)],c2,wA(end),WHITE,CLOTH,np.array([.6,1,1,.85]))
        # hand: palm, four curled fingers and a thumb
        k=(1.0 if kid else (1.06 if girl else 1.22))*big; wH=wt(**{jf:1}); w0=h+np.array([0,.012,0]); pal=[(0,.0195,.0165),(.016,.024,.0165),(.036,.031,.0165),(.056,.0325,.0160),(.068,.030,.0140),(.074,.022,.010)]
        sheet(M,[ring(w0+[.004*k,-y*k,0],[rx*k,0,0],[0,0,rz*k],.9,12) for y,rx,rz in pal][::-1],sk,wH,WHITE,SKIN,1.,cap0=True)
        for i in range(4):
            x=(-.0225+.0150*i)*k; L=[.040,.047,.050,.045][i]*k; b0=w0+[.004*k+x,-.066*k,0]; pts=[b0+[.0+.010*k*u*u*(i-1)*.3,-L*math.sin(min(1.35*u,1.35))/1.0,-sg*L*.62*(1-math.cos(1.30*u))] for u in(0,.35,.7,1.)]; tube(M,pts,np.array([.0088,.0086,.0080,.0058])*k,sk,wH,7,SKIN,WHITE,np.array([.82,1,1,1]),(False,True))
        pts=[w0+np.array(q)*k for q in((.018,-.020,-sg*.002),(.033,-.036,-sg*.006),(.040,-.054,-sg*.012),(.039,-.069,-sg*.017))]; tube(M,pts,np.array([.0125,.0118,.0098,.0066])*k,sk,wH,8,SKIN,WHITE,np.array([.85,1,1,1]),(False,True),ref=(0,0,1))
    # ---- hips and legs
    bot=C(p['bot']); leg=p['leg']; shoe=p.get('shoe','shoe'); sc=C(p.get('shoec','4a3224'))
    if d and leg<1.6: leg={'mini':.6,'knee':.8,'mid':.8,'long':.8}[d['len']]
    if shoe=='boot' and leg>1.5: leg=1.80
    lw,lf,lb=trunk(-.1); zz=legz
    ts=[.16,.06,-.04,-.14,-.24]; rows=[S(AZ(24)[:-1],t,.002) for t in ts]; bh=span*.30
    rows+=[ring([-.004,yh-.24*span-.018*U_,0],[lf*.80,0,0],[0,0,lw*.80],.9,24,ph=math.pi),ring([-.004,yh-.24*span-.040*U_,0],[lf*.35,0,0],[0,0,lw*.45],1.,24,ph=math.pi)]
    # keep the trunk's point order so the rows line up
    for r in range(5,7): c=rows[r].mean(0); f=(.80,.38)[r-5]; rows[r]=(rows[4]-rows[4].mean(0))*[f,0,f]+c
    
    if not d: sheet(M,rows[::-1],bot,[wt(hip=1)]*len(rows),WHITE,CLOTH,np.linspace(.85,1,len(rows)),cap0=True)
    for s,sg in(('F',1.),('B',-1.)):
        a,b,c=J['thigh'+s],J['shin'+s],J['foot'+s]; jt,js,jf='thigh'+s,'shin'+s,'foot'+s; tl=yh-yk; sl_=yk-ya
        cen=lambda q:np.array([0.+.010*U_*math.sin(min(max(q,0),1)*math.pi)-.008*U_*float(SM(1.1,1.5,q))+.0*q,yh-q*tl if q<=1 else yk-(q-1)*sl_,a[2]+(0 if q<=1 else 0)])
        def wL(q):
            if q<.25: k=float(SM(-.12,.22,q)); return wt(**{jt:max(k,.02),'hip':1.001-k})
            k=float(SM(.86,1.14,q)); return wt(**{jt:1.001-k,js:max(k,1e-4)})
        rL=lambda q:float(ip(q,[0,.3,.7,.95,1.08,1.3,1.6,1.9,2.],np.array([1.04,.98,.78,.66,.62,.66,.52,.40,.40] if kid else [1.02,.98,.76,.62,.58,.62,.48,.37,.37])*lr))
        lo=1.93; hide={'long':1.55,'mid':1.12,'knee':.72,'mini':.4}[d['len']] if d else 0; qs=[q for q in(.35,.6,.8,.9,1.,1.1,1.25,1.45,1.7,lo) if q>max(leg-.25,hide) or q==lo]
        if len(qs)>1:
            socks=p.get('socks'); sh=1.98-(.085*U_/sl_ if socks else 0); 
            sheet(M,[ring(cen(q)+[-.006*float(SM(1.05,1.3,q)),0,0],[rL(q)*1.02,0,0],[0,0,rL(q)*.96],1.,12) for q in qs[::-1]],sk,[wL(q) for q in qs[::-1]],WHITE,SKIN)
            if socks and shoe=='shoe':
                q2=[lo,sh+.10,sh+.02,sh]; r=[rL(q)+.005 for q in q2]; rows=[ring(cen(q)+[-.006,0,0],[x,0,0],[0,0,x],1.,12) for q,x in zip(q2,r)]; rows.append(ring(cen(sh-.006)+[-.006,0,0],[r[-1]-.007,0,0],[0,0,r[-1]-.007],1.,12)); sheet(M,rows,[C(socks)]*3+[shade(C(p.get('neck',p['top'])),1.)]*2,wt(**{js:1}),WHITE,CLOTH)
        if not d or (leg>1.05 and d['len']!='long'):
            wd=1.10 if leg>1.5 else 1.16; q0=[-.06,.02,.14,.3,.5,.7,.82,.92,1.,1.08,1.2,1.4,1.62]; qs=[q for q in q0 if q<leg-.05 and q>=hide-.1]+[leg-.03,leg]
            flare=lambda q:1+(.12*float(SM(leg-.7,leg,q)) if leg<1.2 else .22*float(SM(1.2,1.95,q))); rP=lambda q:(rL(q)*wd*flare(q)*(1+.022*math.sin(q*26+sg*2))+.005)*float(ip(q,[-.06,.02,.14,.34,.56],[.38,.66,.80,.92,1.]))
            rows=[ring(cen(q)-[0,0,sg*.016*U_*float(SM(.4,-.05,q))],[rP(q)*1.02,0,0],[0,0,rP(q)*.97],.95,16) for q in qs]; Uv=[uv('leg',np.arange(17)/16,1-q/2.) for q in qs]; Ww=[wL(q) for q in qs]; ao=[.92 if q<.1 else 1 for q in qs]; c_=cen(leg); L_=rows[-1]
            for k_,h_,o in((.93,-.003,.8),(.86,.018,.35)): rows.append(c_+(L_-c_)*k_+[0,h_,0]); Uv.append(Uv[-1]);Ww.append(Ww[-1]);ao.append(o)
            sheet(M,rows[::-1],[1,1,1],Ww[::-1],np.array(Uv[::-1]),CLOTH,np.array(ao[::-1]))
            if leg<1.55 or (shoe!='boot' and man): r=rP(leg)+.004; hh=.022 if leg<1.55 else .012; sheet(M,[ring(c_+[0,y,0],[x*1.02,0,0],[0,0,x*.97],.95,16) for y,x in((-.004,r*.95),(-.001,r+.001),(hh,r),(hh+.003,r-.005))],shade(bot,.80 if np.mean(bot)>.2 else 1.3),wL(leg),WHITE,CLOTH,np.array([.6,1,1,.85]))
        foot(M,np.array([c[0],0,c[2]]),ya,(1.0 if kid else (.98 if girl else 1.16))*(ya/.053 if kid else 1)*min(big,1.25),shoe,sc,C(p.get('solec','f1ece0' if shoe=='shoe' else '3a2a20')),sk,jf,js,sg,rL(1.9),ya,man)
    # ---- skirts and robes
    if d:
        yb={'mini':yk+.12*(yh-yk),'knee':yk-.01,'mid':(yk+ya)/2,'long':ya+.018}[d['len']]; fl=d.get('flare',.3); pl=d.get('pl',1); K=44; R=10; rows=[];Uv=[];Ww=[];ao=[]; t0=.30 if not p.get('wrap') else .2; w,f,b=trunk(-.12); y0=yh+t0*span
        for i in range(R+1):
            u=i/R; y=y0+(yb-y0)*u; a=AZ(K); t=t0-u*(t0+.12)*2.2; base=S(a,max(t,-.12),.014); ax=base-[cx(max(t,-.12)),0,0]; g=1+fl*1.05*max(0,u-.16)+(.02 if pl>.5 else 0)*u; pleat=.017*pl*u*np.sin(a*9)+.008*u*np.sin(a*4+1.3)
            q=ax*[g,0,g]; n_=q/np.maximum(np.linalg.norm(q,axis=1,keepdims=True),1e-6); q=q+n_*pleat[:,None]; q[:,1]=y+.004*np.sin(a*9)*u; rows.append(q); Uv.append(uv('skirt',(a+math.pi)/TAU,1-u)); s_=.5+.5*np.tanh(np.sin(a)*2.4); k=.80*float(SM(.05,.9,u)); W=np.zeros((K+1,13)); W[:,0]=1-k; W[:,BI['thighF']]=k*s_; W[:,BI['thighB']]=k*(1-s_)
            if d['len'] in('mid','long'): z=.45*float(SM(.55,1.,u)); W[:,BI['thighF']]-=k*s_*z; W[:,BI['thighB']]-=k*(1-s_)*z; W[:,BI['shinF']]+=k*s_*z; W[:,BI['shinB']]+=k*(1-s_)*z
            Ww.append(W); ao.append(1.+.10*np.sin(a*9)*u*pl)
        e=rows[-1]
        for k_,h_,o in((.985,-.003,.75),(.95,.03,.33)): rows.append(e*[k_,1,k_]+[0,h_,0]); Uv.append(Uv[-1]);Ww.append(Ww[-1]);ao.append(np.full(K+1,o))
        sheet(M,np.array(rows)[::-1],[1,1,1],np.array(Ww)[::-1],np.array(Uv)[::-1],CLOTH,np.array(ao)[::-1],wrap=False)
        if not beltc and not p.get('wrap') and p['top']!=d.get('c',p['top']): r=[S(AZ(28)[:-1],t0-.01+q/span,o) for q,o in((-.014,.010),(-.013,.025),(.012,.025),(.014,.006))]; sheet(M,r,shade(C(d.get('hem',d.get('c',p['top']))),.95),wT(t0),WHITE,CLOTH)
    if 'apron' in p:
        c=C(p['apron']); yb=yk+.05; rows=[];Ww=[]
        for i in range(10):
            u=i/9; t=.74-u*(.74-tt(yb)); hw=.52 if t>.32 else 1.05; a=np.linspace(hw,-hw,9); tq=max(t,-.10); q=S(a,tq,.034+(.03*SM(.2,-.3,t))); g=1+(d.get('flare',.2) if d else .06)*1.0*max(0,-t)*.55; q[:,0]*=g; q[:,2]*=g; q[:,1]=yh+t*span; q[:,0]+=.004*np.cos(a*8)*u; rows.append(q); k=.45*float(SM(.0,-1.,t)); s_=.5+.5*np.tanh(np.sin(a)*2.4); W=wT(np.full(9,t)); W=W*(1-k); W[:,BI['thighF']]+=k*s_; W[:,BI['thighB']]+=k*(1-s_); Ww.append(W)
        rows=np.array(rows);Ww=np.array(Ww); sheet(M,rows[::-1],c,Ww[::-1],WHITE,CLOTH,wrap=False); sheet(M,rows[::-1]-[.008,0,0],shade(c,.5),Ww[::-1],WHITE,CLOTH,wrap=False,flip=True,line=0.); strip([(x,.31) for x in np.linspace(-math.pi+.01,math.pi-.01,30)],.022,.036,shade(c,.88),.005)
        for s in(-1,1): strip([(s*.42,.74),(s*.50,.90),(s*.62,1.02),(s*.9,1.10)],.016,.022,shade(c,.88),.005)
    if 'neck' in p:   # a chunky scarf with a tail
        c=C(p['neck']); K=26; a=np.arange(K)/K*TAU; rr=nrad*1.42; rows=[]
        for i in range(11):
            th=i/10*TAU; r=.026*(1+.16*np.sin(a*5+th*2)); rows.append(np.stack([ncx+(rr+r*math.cos(th))*np.cos(-a),ncy+.004+r*1.15*math.sin(th)-.016*np.cos(a),(rr+r*math.cos(th))*np.sin(-a)*1.04],-1))
        sheet(M,rows,c,wt(torso=.85,head=.15),WHITE,CLOTH,np.array([1,1,1,1,.85,.6,.55,.6,.75,.95,1])); path=[(.34,1.10),(.33,1.0),(.30,.88),(.27,.74),(.25,.58),(.24,.44)]; strip(path,[.040,.046,.050,.052,.054,.056],.024,c,.011,cols=np.array([c,c,c,c,shade(c,1.3) if np.mean(c)<.6 else shade(c,.75),c]))
        ball(M,S(.36,1.06,.036),(.022,.026,.026),c,wt(torso=1),10,7)
    if 'pack' in p:   # the travel pack
        c1,c2=C(p['pack'])**.85,C(p.get('pack2',p['pack']))**.85; wB=wt(torso=1); bx=S(math.pi,.62,0)[0]; cy=yh+.60*span; k=U_; cream=C('d8b680'); gold=C('e2b950')
        ball(M,(bx-.055*k,cy,0),(.062*k,.140*k,.112*k),c1,wB,20,12,CLOTH,.52); ball(M,(bx-.112*k,cy-.052*k,0),(.032*k,.062*k,.078*k),c2,wB,16,9,CLOTH,.55); ball(M,(bx-.060*k,cy+.088*k,0),(.071*k,.058*k,.118*k),c2,wB,20,9,CLOTH,.6)
        for s in(-1,1): ball(M,(bx-.05*k,cy-.055*k,s*.118*k),(.040*k,.056*k,.022*k),c2,wB,12,8,CLOTH,.65); tube(M,[(bx-.128*k,cy+.075*k,s*.045*k),(bx-.139*k,cy+.03*k,s*.045*k),(bx-.136*k,cy-.005*k,s*.045*k)],.0075*k,cream,wB,6); ball(M,(bx-.141*k,cy+.026*k,s*.045*k),(.007*k,.011*k,.013*k),gold,wB,8,6,HARD,.6)
        ro=lambda z,r:ring((bx-.055*k,cy+.172*k,z),[r,0,0],[0,r,0],1.,14); rl=C('e6c78e'); Z=np.array([-.140,-.140,-.132,.132,.140,.140])*k; sheet(M,[ro(z,r*k) for z,r in zip(Z,(.004,.026,.034,.034,.026,.004))],np.array([shade(rl,.7),rl,rl,rl,rl,shade(rl,.7)]),wB,WHITE,CLOTH,flip=False)
        for s in(-1,1): sheet(M,[ro(s*.07*k+z,r*k) for z,r in((-.009,.033),(-.007,.037),(.007,.037),(.009,.033))],C('7a4a2a'),wB,WHITE,CLOTH)
        for s in(-1,1): strip([(s*2.35,1.02),(s*2.0,1.115),(s*1.55,1.135),(s*1.10,1.09),(s*.86,.98),(s*.80,.82),(s*.86,.64),(s*1.05,.46),(s*1.45,.34),(s*2.0,.28),(s*2.5,.26)],.030*k,.020+(.012 if 'vest' in p or 'jacket' in p else 0),c2,.009); ball(M,S(s*.81,.80,.033+(.012 if 'vest' in p else 0)),(.007,.013,.018),gold,wB,8,6,HARD,.6)
def foot(M,o,ya,k,shoe,col,sole,sk,jf,js,sg,rl,yan,man):
    W=wt(**{jf:1}); sh=lambda c,q:np.clip(np.asarray(c)*q,0,1); K=22
    def out(xb,xf,w,y,sq=.80,toe=.0):   # shoe outline seen from above
        t=-np.arange(K)/K*TAU; c,s=np.cos(t),np.sin(t); X=np.where(c>0,xf,-xb)*np.sign(c)*np.abs(c)**sq; q=np.clip((X-xb)/(xf-xb),0,1); hw=w*(.80+.30*SM(.25,.72,q)-.06*SM(.8,1,q)); return np.stack([X+0*X,np.broadcast_to(y,X.shape)+toe*SM(.6,1,q),hw*np.sign(s)*np.abs(s)**sq+sg*.004*SM(.4,1,q)],-1)*k+o
    if shoe in('sandal','bare'):
        rows=[out(-.055,.118,.040,y+.012) for y in(0,)]
        prof=[(0.012,.112,.0375,-.050),(.022,.116,.039,-.053),(.034,.108,.037,-.053),(.046,.086,.034,-.051),(.060,.058,.031,-.048),(.078,.040,.0285,-.044)]; sheet(M,[out(xb,xf,w,y) for y,xf,w,xb in prof]+[ring(o+[-.002,yan+.045*k,0],[rl,0,0],[0,0,rl*.95],1.,K)],sk,[W]*5+[wt(**{jf:.6,js:.4}),wt(**{js:1})],WHITE,SKIN,np.array([.6,.9,1,1,1,1,1]),cap0=True)
        for i in range(5): z=(-.026+.0128*i)*(1 if sg<0 else -1); ball(M,o+np.array([(.112-[0,.002,.007,.014,.023][i]),.026-.002*i,-z*1.0])*k,np.array([.016,.0115,[.0115,.0088,.0082,.0078,.0074][i]])*k,sk,W,8,6,SKIN)
        if shoe=='sandal':
            sheet(M,[out(-.060,.132,.043,y,toe=0) for y in(0.,.002,.013,.015)],sh(col,.8),W,WHITE,HARD,np.array([.5,.8,1,1]),cap0=True,cap1=True)
            for x0,h,w in((.070,.052,.018),(.020,.072,.016)):
                a=np.linspace(-1.5,1.5,11); q=np.stack([np.full(11,x0),np.maximum(h*np.cos(a)**.7+.008,.010),np.sin(a)*.0405],-1); r=[q+[-w/2,-.001,0],q+[-w/2,.005,0],q+[w/2,.005,0],q+[w/2,-.001,0]]; sheet(M,np.array(r)*k+o,col,W,WHITE,HARD,wrap=False,flip=False)
        return
    bt=shoe=='boot'
    sheet(M,[out(-.062,.126,.0415,.000),out(-.066,.133,.0445,.004),out(-.067,.136,.0455,.016,toe=.004),out(-.064,.131,.0435,.024,toe=.006)],[sh(sole,.7),sole,sole,sh(sole,.92)],W,WHITE,HARD,np.array([.5,.85,1,.8]),cap0=True)
    prof=[(.022,.127,.0418,-.061,.006),(.034,.128,.0420,-.0615,.006),(.046,.117,.0405,-.061,.004),(.058,.092,.0380,-.059,.002),(.070,.064,.0355,-.056,0),(.084,.046,.0335,-.052,0),(.096,.038,.0325,-.050,0)]
    rows=[out(xb,xf,w,y,.84,toe) for y,xf,w,xb,toe in prof]; cap_=np.array([sh(col,1.)]*len(rows))[:,None]*np.ones((1,K,1)); X=np.array(rows)[...,0]-o[0]
    if not bt and man: tc=SM(.082,.090,X/k)*SM(.060,.050,(np.array(rows)[...,1]-o[1])/k); cap_=cap_*(1-tc[...,None])+np.clip(np.asarray(sole),0,1)*tc[...,None]
    if bt:
        rows+=[ring(o+[-.004,y*k,0],[r*k,0,0],[0,0,r*.95*k],1.,K) for y,r in((.125,.0435),(.165,.0465),(.195,.0490))]; n=3; cap_=np.concatenate([cap_,np.broadcast_to(col,(3,K,3))])
        rows+=[ring(o+[-.004,y*k,0],[r*k,0,0],[0,0,r*.95*k],1.,K) for y,r in((.197,.0465),(.180,.042))]; cap_=np.concatenate([cap_,np.broadcast_to(sh(col,.5),(2,K,3))]); Ww=[W]*6+[wt(**{jf:.8,js:.2})]+[wt(**{jf:.3,js:.7})]+[wt(**{js:1})]*4; sheet(M,rows,cap_,Ww,WHITE,HARD,np.r_[.75,np.ones(len(rows)-3),.7,.4])
        tr=sh(col,1.45) if np.mean(col)<.45 else sh(col,.7); sheet(M,[ring(o+[-.004,y*k,0],[r*k,0,0],[0,0,r*.95*k],1.,K) for y,r in((.172,.0475),(.173,.0530),(.198,.0540),(.200,.0480))],tr,wt(**{js:1}),WHITE,CLOTH)
        r=[ring(o+np.array([.006,y,0])*k,np.array([.050,.018,0])*q*k,np.array([0,0,.0385])*q*k,.9,K) for y,q in((.066,.98),(.066,1.05),(.079,1.05),(.079,.98))]; sheet(M,r,tr,W,WHITE,HARD)
    else:
        rows+=[ring(o+[-.006,.104*k,0],[.0445*k,0,0],[0,0,.0325*k],1.,K),ring(o+[-.006,.103*k,0],[.038*k,0,0],[0,0,.0265*k],1.,K),ring(o+[-.006,.085*k,0],[.034*k,0,0],[0,0,.024*k],1.,K)]; cap_=np.concatenate([cap_,np.broadcast_to(sh(col,1.15),(1,K,3)),np.broadcast_to(sh(col,.8),(1,K,3)),np.broadcast_to(sh(col,.4),(1,K,3))]); sheet(M,rows,cap_,W,WHITE,HARD,np.r_[.75,np.ones(len(rows)-3),.8,.4])
        if man:
            for i in range(4): x=.090-.0150*i; y=.0605+.0118*i; q=np.linspace(-.016-.001*i,.016+.001*i,5); tube(M,np.stack([x-.0*q,y+.0035*np.cos(q/.016*1.2),q],-1)*k+o,.0030*k,C('fbf8f0') if np.mean(col)<.75 else sh(col,.55),W,6,HARD)
# ------------------------------------------------------------------ putting a character together
def comps(S):   # pieces of a surface, joined by position
    k=np.round(S['P']*20000).astype(np.int64); _,inv=np.unique(k,axis=0,return_inverse=True); inv=inv.ravel(); par=np.arange(inv.max()+1); F=inv[S['F']]
    while True:   # label spreading
        m=par[F].min(1); q=par.copy(); [np.minimum.at(q,F[:,i],m) for i in range(3)]; q=q[q]
        if (q==par).all(): break
        par=q
    return par[inv]
def take(M,S,keep,kind,U=None,gamma=1.,ao=1.,col=None):
    f=S['F'][keep[S['F']].all(1)]
    if not len(f): return
    ix,inv=np.unique(f,return_inverse=True); c=S['C'][ix,:3]**gamma if col is None else np.ones((len(ix),3))*col; M.p.append((S['P'][ix],S['N'][ix],np.broadcast_to(np.asarray(WHITE if U is None else U[ix],float),(len(ix),2)),c,S['W'][ix],np.full(len(ix),kind),np.broadcast_to(ao,(len(S['P']),))[ix],np.where(S['C'][ix,3]<.5,0.,1.))); M.f.append(inv.reshape(-1,3)+M.n); M.n+=len(ix)
def build(n,p):
    j,ibm,S=load(SRC+n+'.glb'); info=json.load(open(SRC+n+'.json')); O=info['o']; M=Mesh(); B=S['body']; man=p.get('person',0); kid=p.get('kid',0); girl=p['g']=='female'
    face=cv2.imread(SRC+n+'.jpg')[...,::-1].astype(np.float32)/255; H=face.shape[0]; face=face[:,:face.shape[1]//2]; s=1024 if kid else 512; face=cv2.resize(face,(s,s),interpolation=cv2.INTER_AREA if s<H else cv2.INTER_CUBIC)
    isH=(B['U'][:,0]<.5)&(B['W'][:,2]>.0); U=np.stack([B['U'][:,0]*2/1.5,B['U'][:,1]],-1); nk=isH&(B['U'][:,0]<.0045)&(np.abs(B['U'][:,1]-.5)<.01)
    # gltf stores v downwards already; the shading value lived in COLOR.r at half strength
    a=.5+.5*B['C'][:,0]; take(M,B,isH,SKIN,U,1.,a,1.)
    low=B['P'][nk]; yy=low[:,1].min(); r=low[np.abs(low[:,1]-yy)<.004]; ncx=(r[:,0].max()+r[:,0].min())/2; nrad=np.hypot(r[:,0]-ncx,r[:,2]).mean()
    g=1.; 
    if 'hair' in S: take(M,S['hair'],np.ones(len(S['hair']['P']),bool),HAIR,None,g)
    if 'extra' in S:
        E=S['extra']; l=comps(E); keep=np.zeros(len(l),bool)
        for q in np.unique(l):
            m=l==q; w=E['W'][m].mean(0); onlyhead=w[2]>.98; skirt=w[7]+w[10]>.02 and w[0]>.05 and w[8]+w[11]<.02
            if onlyhead or (not man and not skirt): keep[m]=True
            if man and p.get('hat') and p['hat'][0]=='scarf' and not onlyhead and w[1]>.98 and E['P'][m][:,1].max()>O['head'][1]+.01 and np.ptp(E['P'][m][:,2])>.12: keep[m]=True   # the wrap of a headscarf
        take(M,E,keep,HARD if not man else CLOTH,None,g)
    info['robe']={'long':.45,'mid':.62,'knee':.85,'mini':1.}[p['skirt']['len']] if p.get('skirt') else 1.; json.dump(info,open(HUM+n+'.json','w',newline='\n'))
    q=dict(p)
    if not man: q['seed']=p.get('seed',1)
    body(q,O,M,nrad,ncx,girl,kid); m=M.out(); sw=abs(O['uarmF'][2]); hang=-.22 if p.get('hang') else (-.10 if not p.get('skirt') else .25)
    A=paint(q,s,face,TAU*sw*.88,(1.14-hang)*(O['uarmF'][1]-O['hip'][1]),.35,None); cv2.imwrite(HUM+n+'.jpg',np.round(np.clip(A,0,1)*255).astype(np.uint8)[...,::-1],[1,92])
    out={'body':m}
    if 'eye' in S: e=S['eye']; e['U2']=np.zeros((len(e['P']),2)); out['eye']=e
    save(HUM+n+'.glb',j,ibm,out); t=sum(len(x['F']) for x in S.values()); print(n,'tris',t,'->',len(m['F']),'verts',len(m['P']),flush=True)
if __name__=='__main__':
    P=specs(); names=sys.argv[1].split(',') if len(sys.argv)>1 else list(P)
    if len(names)>3:   # several at once, leaving the computer room to breathe
        from concurrent.futures import ProcessPoolExecutor as X
        with X(6) as x: [f.result() for f in [x.submit(build,n,P[n]) for n in names]]
    else: [build(n,P[n]) for n in names]
