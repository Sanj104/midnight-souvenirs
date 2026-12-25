import anime as AN
import numpy as np,cv2,json,gzip,glob,os,sys,struct,math,zlib
from scipy.spatial import cKDTree
from scipy import sparse
D='/home/claude/mh/anny/anny/data/mpfb2/'; EY='/home/claude/mh/makehuman/makehuman/data/eyes/'; OUT='/home/claude/MidnightSouvenirs/world/hum/'; os.makedirs(OUT,exist_ok=True)
C=lambda h:np.array([int(h[i:i+2],16) for i in(0,2,4)],np.float32)/255
# ---------------------------------------------------------------- base mesh
if not os.path.exists('base.npz'):
    V=[];T=[];G={};cur=None
    for l in open(D+'3dobjs/base.obj'):
        if l[:2]=='v ': V.append([float(x) for x in l.split()[1:4]])
        elif l[:3]=='vt ': T.append([float(x) for x in l.split()[1:3]])
        elif l[:2]=='g ': cur=l.split()[1]
        elif l[:2]=='f ':
            q=[[int(y) for y in (x.split('/')+['1'])[:2]] for x in l.split()[1:]]
            if len(q)==3:q.append(q[2])
            G.setdefault(cur,[]).append(q)
    np.savez('base.npz',V=np.array(V),T=np.array(T),**{'g_'+k:np.array(v)-1 for k,v in G.items()})
B=np.load('base.npz'); BV=B['V']; BT=B['T']; NV=len(BV); _tc={}
def tgt(n):
    if n not in _tc:
        d=np.zeros((NV,3),np.float32)
        for l in gzip.open(D+'targets/'+n+'.target.gz','rt'):
            if l[0]!='#' and l.strip(): p=l.split(); d[int(p[0])]=[float(x) for x in p[1:4]]
        _tc[n]=d
    return _tc[n]
W8=json.load(open(D+'rigs/standard/weights.game_engine.json'))['weights']
BONES=['hip','torso','head','uarmF','farmF','uarmB','farmB','thighF','shinF','footF','thighB','shinB','footB']; PAR=[-1,0,1,0,3,0,5,0,7,8,0,10,11]
def bone(b):
    s='B' if b.endswith('_l') else 'F'; k=b.split('_')[0]
    if b=='pelvis' or b=='Root': return [('hip',1)]
    if b=='spine_01': return [('hip',.5),('torso',.5)]
    if k in('spine','clavicle'): return [('torso',1)]
    if b=='neck_01': return [('torso',.45),('head',.55)]
    if b=='head': return [('head',1)]
    return [({'upperarm':'uarm','lowerarm':'farm','thigh':'thigh','calf':'shin','foot':'foot','ball':'foot'}.get(k,'farm')+s,1)]
WT=np.zeros((NV,13),np.float32)
for b,l in W8.items():
    for n,k in bone(b):
        for i,x in l: WT[i,BONES.index(n)]+=x*k
WT/=np.maximum(WT.sum(1,keepdims=True),1e-6)
def joint(V,n): return V[np.unique(B['g_joint-'+n][...,0])].mean(0)
def lap(F,n):
    e=np.concatenate([F[:,[0,1]],F[:,[1,2]],F[:,[2,3]],F[:,[3,0]]]); e=e[e[:,0]!=e[:,1]]; e=np.concatenate([e,e[:,::-1]]); A=sparse.coo_matrix((np.ones(len(e)),(e[:,0],e[:,1])),(n,n)).tocsr(); A.data[:]=1; d=np.maximum(np.asarray(A.sum(1)).ravel(),1); return sparse.diags(1/d)@A
def normals(V,F):
    n=np.cross(V[F[:,2]]-V[F[:,0]],V[F[:,3]]-V[F[:,1]]); N=np.zeros_like(V); [np.add.at(N,F[:,k],n) for k in range(4)]; return N/np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-9)
def noise3(P,f,seed=0):
    P=P*f+seed*7.31; I=np.floor(P).astype(np.int64); f_=P-I; f_=f_*f_*(3-2*f_); r=0
    for k in range(8):
        o=np.array([k&1,k>>1&1,k>>2&1]); J=(I+o)&1023; h=(J[...,0]*73856093^J[...,1]*19349663^J[...,2]*83492791)%100003/100003.; w=np.prod(np.where(o,f_,1-f_),-1); r=r+h*w
    return r
SM=lambda a,b,x:(lambda k:k*k*(3-2*k))(np.clip((x-a)/(b-a),0,1))
mask={k:cv2.imread(D+'textures/mpfb_%s.jpg'%k,0) for k in('lips','eyelids','ears','fingernails','inside-mouth')}
BF=B['g_body']   # faces: [f,4,(v,t)]
def shape(p):
    g=p['g']; r=p['race']; V=BV.copy().astype(np.float32)
    ages=p['age'] # dict age->weight
    for a,w in ages.items():
        for e,x in r.items(): V+=tgt(f'macrodetails/{e}-{g}-{a}')*w*x
        mu,we=p.get('mu','averagemuscle'),p.get('we','averageweight')
        if isinstance(we,(int,float)): V+=(tgt(f'macrodetails/universal-{g}-{a}-{mu}-averageweight')*(1-abs(we))+tgt(f'macrodetails/universal-{g}-{a}-{mu}-{"max" if we>0 else "min"}weight')*abs(we))*w
        else: V+=tgt(f'macrodetails/universal-{g}-{a}-{mu}-{we}')*w
    q=np.random.default_rng(p['seed'])
    for t,w in p.get('t',{}).items(): 
        if '|' in t: a,b=t.split('|'); V+=tgt(a+'/l-'+b)*w; V+=tgt(a+'/r-'+b)*w
        else: V+=tgt(t)*w
    for d,names in {'nose':['nose-width2','nose-scale-vert','nose-point-width','nose-volume','nose-hump'],'chin':['chin-width','chin-height','chin-prominent'],'mouth':['mouth-scale-horiz','mouth-lowerlip-volume','mouth-upperlip-volume'],'head':['head-scale-horiz','head-fat']}.items():
        for n in names: s=q.uniform(-.3,.3); V+=tgt(f'{d}/{n}-'+('incr' if s>0 else 'decr'))*abs(s)
    s=p.get('smile',.5)
    for u in glob.glob(D+'targets/expression/units/caucasian/*corner-puller*'): V+=tgt(u[len(D+'targets/'):-10])*s
    return V*.1    # to metres
def build(name,p,hero=False):
    p=dict(p)
    if p.get('shoe')=='boot' and p['leg']>1.6: p['leg']=1.95
    d_=p.get('skirt')
    if d_ and p['leg']<1.6: p['bot']=d_.get('c',p['bot']); p.pop('bpat',None); p['leg']={'mini':.6,'knee':.85,'mid':1.3,'long':1.6}[d_['len']]
    hx_=lambda c:''.join('%02x'%int(round(255*min(1,x))) for x in c); p=dict(p); p['skin']=hx_(C(p['skin'])**.90*np.array([1.03,.985,.96]))
    for k in('pack','pack2'):
        if k in p: p[k]=hx_(C(p[k])**.8)
    V=shape(p); V[:,1]-=V[BF[...,0].ravel(),1].min()
    J={k:joint(V,k) for k in('l-upper-leg','r-upper-leg','l-knee','r-knee','l-ankle','r-ankle','l-shoulder','r-shoulder','l-elbow','r-elbow','l-hand','r-hand','neck','head','spine-4','spine-3','pelvis')}
    # game axes: x forward, y up, z to the character's right
    bk_=p.get('bulk',1.); ax=lambda a:np.stack([a[...,2]*bk_,a[...,1],-a[...,0]*bk_],-1); V=ax(V); J={k:ax(v) for k,v in J.items()}
    hipc=(J['l-upper-leg']+J['r-upper-leg'])/2; hipc=np.array([hipc[0],hipc[1],0]); V[:,0]-=hipc[0]; J={k:v-[hipc[0],0,0] for k,v in J.items()}; hipc[0]=0
    # hang the arms down, bend the elbows a touch
    def rot(a,b):
        a=a/np.linalg.norm(a); b=b/np.linalg.norm(b); v=np.cross(a,b); c=a@b; K=np.array([[0,-v[2],v[1]],[v[2],0,-v[0]],[-v[1],v[0],0]]); return np.eye(3)+K+K@K/(1+c)
    VV=np.zeros_like(V); X={i:(np.eye(3),np.zeros(3)) for i in range(13)}; O={}
    for s,l in(('F','r'),('B','l')):
        sg=1 if s=='F' else -1; S_,E_,H_=J[l+'-shoulder'],J[l+'-elbow'],J[l+'-hand']; R1=rot(E_-S_,np.array([.02,-1,.10*sg])); E2=S_+R1@(E_-S_); R2=rot(R1@(H_-E_),np.array([.02,-1,.05*sg]))@R1
        X[BONES.index('uarm'+s)]=(R1,S_-R1@S_); X[BONES.index('farm'+s)]=(R2,E2-R2@E_); O['uarm'+s]=S_; O['farm'+s]=E2; O['hand'+s]=E2+R2@(H_-E_)
        A_=J[l+'-upper-leg'];K_=J[l+'-knee'];N_=J[l+'-ankle']; RL=rot(K_-A_,np.array([0,-1,0.])); K2=A_+RL@(K_-A_); RS=rot(RL@(N_-K_),np.array([0,-1,0.]))@RL; N2=K2+RS@(N_-K_); X[BONES.index('thigh'+s)]=(RL,A_-RL@A_); X[BONES.index('shin'+s)]=(RS,K2-RS@K_); X[BONES.index('foot'+s)]=(np.eye(3),N2-N_); O['thigh'+s]=A_;O['shin'+s]=K2;O['foot'+s]=N2
    for i,(R,t) in X.items(): VV+=WT[:,i:i+1]*(V@R.T+t)
    V=VV; gy=V[BF[...,0].ravel(),1].min(); V[:,1]-=gy; O={k:v-[0,gy,0] for k,v in O.items()}; hipc[1]-=gy; O['hip']=hipc; O['torso']=hipc.copy(); nk=J['neck']-[0,gy,0]; kidk=p.get('kid',0); V=V+(V-nk)*WT[:,2:3]*(.15*kidk); O['head']=np.array([nk[0],nk[1]+.01,0])
    body=V.copy(); F=BF[...,0]; N=normals(body,F); L=lap(F,NV); top=body[np.unique(F),1].max(); hw=WT[:,2]; hd=np.unique(F)[hw[np.unique(F)]>.6]; chin=body[hd,1].min(); HH=top-chin; hc=np.array([body[hd,0].mean(),chin+HH*.58,0])
    who='kid' if p.get('kid') else 'old' if p.get('old') or p['age'].get('old',0)>.7 else 'ad'; girl=p['g']=='female'
    # the old head becomes a slim neck; an anime head goes on top
    nr_=(np.abs(body[:,1]-(neckY_:=nk[1]+.015))<.014)&(hw>.2)&(np.arange(NV)<13380); ncx=(body[nr_,0].max()+body[nr_,0].min())/2; nrad=min(np.hypot(body[nr_,0]-ncx,body[nr_,2]).mean(),HH*.24)*(.92 if girl or p.get('kid') else 1.)
    HA=HH*{'kid':1.36,'ad':1.20,'old':1.18}[who]; hx=ncx+HA*.045; toW=lambda P:np.asarray(P)*HA+np.array([hx,chin-.004,0]); m=hw>.5; rd=np.hypot(body[:,0]-ncx,body[:,2]); k_=np.where(m&(rd>nrad),nrad/np.maximum(rd,1e-6),1); body[:,0]=ncx+(body[:,0]-ncx)*k_; body[:,2]*=k_; body[m,1]=np.minimum(body[m,1],chin+.10*HA)
    HPT=toW(AN.surf(np.linspace(-math.pi,math.pi,97)[:,None],np.linspace(.3,1,71)[None],.045).reshape(-1,3)); chin=chin-.004; HH=HA; hc=np.array([hx-.02*HA,chin+.45*HA,0]); top=chin+HA*1.05
    N=normals(body,F)
    ua=WT[:,3]+WT[:,5]; fa=WT[:,4]+WT[:,6]; th=WT[:,7]+WT[:,10]; sh=WT[:,8]+WT[:,11]; ft=WT[:,9]+WT[:,12]; to=WT[:,0]+WT[:,1]
    # how far along each arm and leg a point lies
    def along(a,b,P): d=b-a; return ((P-a)@d)/(d@d)
    def arm_t(P): return np.where(P[...,2]>0,along(O['uarmF'],O['farmF'],P),along(O['uarmB'],O['farmB'],P))
    def farm_t(P): return np.where(P[...,2]>0,along(O['farmF'],O['handF'],P),along(O['farmB'],O['handB'],P))
    armw=ua+fa; sl=p['sleeve']; leg=p['leg']; yk=O['shinF'][1]; ya=O['footF'][1]; yh=hipc[1]; neckY=nk[1]
    # ---- cloth pieces as cut-outs of a softened, slightly larger body
    P0=body.copy(); soft=body.copy()
    for _ in range(26 if not p.get('kid') else 90): soft[:13380]=(.45*soft+.55*(L@soft))[:13380]
    soft2=body.copy()
    for _ in range(9): soft2[:13380]=(.45*soft2+.55*(L@soft2))[:13380]
    brk=0
    fold=lambda Q,s:(noise3(Q*[1,.45,1],16,s)-.5)*.6+(noise3(Q*[1,.6,1],34,s+3)-.5)*.35
    Ns=normals(soft2,F)
    torsoR=np.clip(to*1.6,0,1); mix=torsoR[:,None]; clo=soft2*(1-mix)+soft*mix
    if p.get('kid'):
        c_=(np.arange(NV)<13380)&(to>.8)&(body[:,0]>0)&(body[:,1]>yh+.10)&(body[:,1]<neckY-.05); lim=np.interp(body[:,1],[yh+.10,neckY-.05],[np.percentile(clo[c_&(np.abs(body[:,2])<.02),0],50)]*2); w_=SM(0,.02,clo[:,0]-lim)*c_; clo[:,0]-=(clo[:,0]-lim)*w_*.85
    thick=p.get('thick',.011); waist=yh+.055*HH/.22; dress=p.get('skirt')
    crease=np.exp(-((farm_t(body)*np.linalg.norm(O['handF']-O['farmF']))/.05)**2)*armw+np.exp(-((body[:,1]-yk)/.06)**2)*th+np.exp(-((body[:,1]-waist)/.05)**2)*to
    topc=clo+Ns*(thick+.004*torsoR+(.010+.012*crease)*fold(body,p['seed']))[:,None]; botc=clo+Ns*(.006+.006*SM(yh,ya,body[:,1])+(.008+.010*crease)*fold(body,p['seed']+9))[:,None]
    vis=body.copy()
    isTop=(armw<.5)&(hw<.30)&(body[:,1]>waist-.05-.075*p.get('hang',0))&(body[:,1]<neckY+.012*p.get('collarh',1))|(armw>=.5)&(np.where(farm_t(body)>0,1+farm_t(body),arm_t(body))<sl)
    if p.get('sleeveless'): isTop&=~((armw>=.5)&(arm_t(body)>.06))
    isBot=(body[:,1]<=waist-.02)&(armw<.5)&(np.where(body[:,1]>yk,1-(body[:,1]-yk)/(yh-yk),1+(yk-body[:,1])/(yk-ya))<leg)&(ft<.6)
    shoe=p.get('shoe','shoe'); isShoe=(ft>.35)&(body[:,1]<ya+(.02 if shoe!='boot' else .10))|((sh>.5)&(shoe=='boot')&(body[:,1]<ya+.12)); 
    if shoe in('bare','sandal'): isShoe[:]=False
    if shoe=='boot': isBot&=~(body[:,1]<ya+.07)
    # shoes: heavy smoothing hides the toes, then a flat sole
    sv=body.copy(); fm=np.where(ft>.2)[0]
    for _ in range(60): sv[fm]=(.4*sv+.6*(L@sv))[fm]
    sv=sv+normals(sv,F)*.010; sv[:,0]+=np.where(sv[:,0]>O['footF'][0],.012,0)*SM(.0,.12,sv[:,0]-O['footF'][0]); sole=SM(.045,.018,sv[:,1])[:,None]; sv=sv+np.stack([(sv[:,0]-O['footF'][0])*.06,-sv[:,1],np.zeros(NV)],-1)*sole*np.array([1,.95,1])
    # straight hems: points near a cut line slide onto it
    cutT=waist-.05-.075*p.get('hang',0); m=(armw<.5)&(np.abs(body[:,1]-cutT)<.024); topc[m,1]=cutT
    cutL=yk+(1-leg)*(yh-yk) if leg<1 else yk-(leg-1)*(yk-ya); m=(armw<.5)&(np.abs(body[:,1]-cutL)<.024); botc[m,1]=cutL
    at=np.where(farm_t(body)>0,1+farm_t(body),arm_t(body))
    for s_,sg in(('F',1),('B',-1)):
        va=(O['farm'+s_]-O['uarm'+s_]) if sl<=1 else (O['hand'+s_]-O['farm'+s_]); dt=sl-at; m=(armw>.5)&(body[:,2]*sg>0)&(np.abs(dt)*np.linalg.norm(va)<.020); topc[m]+=dt[m,None]*va
    kind=np.zeros(NV,int); kind[isBot]=2; kind[isTop]=1; kind[isShoe]=3
    parts=[]   # (verts, normals, uv, colour, weights, faces)
    fk=lambda m:m[F].all(1)
    hidden=fk(isTop|isBot|isShoe)
    # a face stays skin unless every corner is well under cloth
    T_=BF[...,1]
    def push(P,Fs,Ts,kindv,flag): parts.append((P,Fs,Ts,kindv,flag))
    push(body,F[~hidden],T_[~hidden],0,1)
    anyv=lambda m:m[F].sum(1)>=3
    if not dress or p.get('legs_under',1): push(botc,F[anyv(isBot)],T_[anyv(isBot)],2,0)
    push(topc,F[anyv(isTop)],T_[anyv(isTop)],1,0)
    if isShoe.any(): push(sv,F[anyv(isShoe)],T_[anyv(isShoe)],3,0)
    # ---- one texture: head on the left, body on the right
    S=p.get('res',1024 if hero else 640); uvh=BT[np.unique(T_[(hw[F]>.75).all(1)])]; lo=uvh.min(0)-.004; hi=uvh.max(0)+.004; sc=max(hi-lo)
    # the front of the face only, so it gets most of the picture
    AW,AH=S*2,S
    headface=(hw[F]>.75).all(1); ff=BT[T_]; 
    def uvmap(t,ishead): u=t.copy(); return np.where(ishead[:,None,None],(u-lo)/sc*[.5,1],u*[.5,1]+[.5,0])
    pos=np.zeros((AH,AW,3),np.float32); nor=np.zeros_like(pos); kd=np.full((AH,AW),-1,np.int8); cov=np.zeros((AH,AW),np.uint8)
    def raster(Pv,Nv,Fs,Uv,k):
        px=Uv*[AW,AH]; px[...,1]=AH-px[...,1]
        for f,u in zip(Fs,px):
            for tri in((0,1,2),(0,2,3)):
                a=u[list(tri)]; x0,y0=np.maximum(np.floor(a.min(0)).astype(int)-1,0); x1,y1=np.minimum(np.ceil(a.max(0)).astype(int)+1,[AW,AH])
                if x1<=x0 or y1<=y0: continue
                d=(a[1,1]-a[2,1])*(a[0,0]-a[2,0])+(a[2,0]-a[1,0])*(a[0,1]-a[2,1])
                if abs(d)<1e-9: continue
                X_,Y_=np.meshgrid(np.arange(x0,x1)+.5,np.arange(y0,y1)+.5); w0=((a[1,1]-a[2,1])*(X_-a[2,0])+(a[2,0]-a[1,0])*(Y_-a[2,1]))/d; w1=((a[2,1]-a[0,1])*(X_-a[2,0])+(a[0,0]-a[2,0])*(Y_-a[2,1]))/d; w2=1-w0-w1; e=-1.2/max(1,math.sqrt(abs(d))); m=(w0>e)&(w1>e)&(w2>e)
                if not m.any(): continue
                w=np.stack([w0[m],w1[m],w2[m]],-1); ys,xs=np.where(m); ys+=y0; xs+=x0; q=f[list(tri)]; pos[ys,xs]=w@Pv[q]; nor[ys,xs]=w@Nv[q]; kd[ys,xs]=k; cov[ys,xs]=1
    order=[]
    for P,Fs,Ts,k,fl in parts:
        ih=(hw[Fs]>.75).all(1) if k==0 else np.zeros(len(Fs),bool); U=uvmap(BT[Ts],ih); order.append((P,Fs,U,k,fl)); raster(P,normals(P,F),Fs,U,k)
    # original uv of each texel, to look into the painted masks
    yy,xx=np.mgrid[0:AH,0:AW]; ux=(xx+.5)/AW; uy=1-(yy+.5)/AH; left=ux<.5; ou=np.where(left,ux*2*sc+lo[0],(ux-.5)*2); ov=np.where(left,uy*sc+lo[1],uy)
    def look(m): return cv2.remap(mask[m],(ou*2048).astype(np.float32),((1-ov)*2048).astype(np.float32),cv2.INTER_LINEAR).astype(np.float32)/255
    img=np.zeros((AH,AW,3),np.float32); sk=C(p['skin']); hairc=C(p['hair']); n1=noise3(pos,60,1);n2=noise3(pos,260,2);n3=noise3(pos,18,3)
    img[:]=sk*(.985+.03*SM(.2,.8,n3))[...,None]
    # ---- cloth paint
    Y=pos[...,1]; Z=pos[...,2]; X1=pos[...,0]; weave=.98+.04*noise3(pos,90,12); fo=fold(pos,p['seed']); shade=np.ones(Y.shape)[...,None]
    def dye(col,pat=None):
        base=np.broadcast_to(C(col),img.shape).copy()
        if pat:
            t,c2=pat[0],C(pat[1]); w=pat[2] if len(pat)>2 else .05
            r=np.arctan2(Z,X1)*.16
            if t=='stripe': m=SM(.44,.50,np.abs((Y/w)%1-.5)*1)<.5
            elif t=='vert': m=((r/w)%1)<.5
            elif t=='check': m=(((Y/w)%1<.5).astype(int)+((r/w)%1<.5))==1; base=base*.5+C(col)*.5
            elif t=='dots': a=(Y/w)%1-.5; b_=((r/w)+.5*(np.floor(Y/w)%2))%1-.5; m=a*a+b_*b_<.06
            elif t=='flower': a=(Y/w)%1-.5; b_=((r/w)+.5*(np.floor(Y/w)%2))%1-.5; q=np.arctan2(a,b_); m=np.hypot(a,b_)<.20+.10*np.cos(q*5)
            elif t=='border': m=((Y/w)%1<.12)|((Y/w)%1>.5)&((Y/w)%1<.56)
            elif t=='tri': m=np.abs((r/w)%1-.5)*1.2+.15<((Y/w)%1)
            elif t=='denim': base=base*(.82+.36*noise3(pos*[1,.25,1],330,13))[...,None]; base+=.10*SM(.12,.0,np.abs(X1-pos[...,0].max()*.7))[...,None]; m=np.zeros(Y.shape,bool)
            else: m=np.zeros(Y.shape,bool)
            base=np.where(m[...,None],c2,base)
        return base*shade
    ln=lambda d,w:np.exp(-(d/w)**2)[...,None]
    tp=dye(p['top'],p.get('tpat')); a_t=np.where(farm_t(pos)>0,1+farm_t(pos),arm_t(pos)); far=(np.abs(Z)>abs(O['uarmF'][2])*.86)&(a_t>.02)
    if 'vest' in p: v=np.abs(Z)>.035+.05*SM(waist+.1,neckY,Y)*0; tp=np.where(((~far)&(v|(X1<0)))[...,None],dye(p['vest']),tp); tp=np.where(((~far)&(np.abs(np.abs(Z)-.038)<.006)&(X1>0))[...,None],tp*.55,tp)
    if 'jacket' in p: v=(np.abs(Z)>.028+.12*SM(neckY-.16,neckY,Y)); tp=np.where((far|v|(X1<0))[...,None],dye(p['jacket'],p.get('jpat')),tp); ed=np.abs(np.abs(Z)-(.028+.12*SM(neckY-.16,neckY,Y))); tp=tp*(1-.45*(ln(ed,.004)*((X1>0)&~far)[...,None]))
    if p.get('buttons'): 
        d=np.stack([((Y-waist)/.052%1-.5)*.052,Z-(.0 if 'jacket' not in p else .045)],-1); m=(np.hypot(d[...,0],d[...,1])<.0062)&(X1>0)&~far; tp=np.where(m[...,None],C(p['buttons']),tp); tp=tp*(1-.35*ln(Z,.0022)*((X1>0)&~far&('jacket' not in p))[...,None])
    if p.get('wrap'): # kimono or robe crossing
        d=(Y-neckY+.02)+(-Z)*1.35-.02; d2=(Y-neckY+.02)+(Z)*1.35-.02; m=(np.abs(d)<.022)&(X1>0)&~far|((np.abs(d2)<.022)&(d>0)&(X1>0)&~far); tp=np.where(m[...,None],C(p['wrap']),tp)
    hem=np.exp(-((a_t-sl)/.05)**2)[...,None]*far[...,None]; tp=tp*(1-.30*hem) if 'cuff' not in p else np.where((far&(a_t>sl-.14))[...,None],C(p['cuff'])*shade,tp)
    if 'collar' in p: tp=np.where((Y>neckY-.022)[...,None],C(p['collar'])*shade,tp)
    if 'emblem' in p: m=np.hypot(Y-(neckY-.11),Z)<.030; r_=np.hypot(Y-(neckY-.105),Z-.012)>.026; tp=np.where((m&r_&(X1>0)&~far)[...,None],C(p['emblem']),tp)
    bt=dye(p['bot'],p.get('bpat')); bt=bt*(1-.35*ln(np.abs(Z)-abs(O['thighF'][2])-.055,.0035)); bt=np.where((Y>waist-.045)[...,None],(C(p['belt']) if 'belt' in p else C(p['bot'])*.7)*shade,bt)
    if 'belt' in p: bt=np.where(((Y>waist-.043)&(np.abs(Z)<.018)&(X1>0))[...,None],C('d8b050'),bt)
    sc_=C(p.get('shoec','4a3224')); so=np.where((Y<.022)[...,None],C(p.get('solec','e8e0d0')),sc_*np.ones(Y.shape)[...,None]); lace=(np.abs(Z-np.sign(Z)*abs(O['footF'][2]))<.014)&(X1>O['footF'][0]+.02)&(((X1/.014)%1)<.35)&(Y>.045); so=np.where((lace&(shoe=='shoe'))[...,None],C('f2ece0'),so)
    for kk,a in((1,tp),(2,bt),(3,so)): img=np.where((kd==kk)[...,None],a,img)
    if p.get('socks'): m=(kd==0)&(Y<ya+.09)&(Y>0); img=np.where(m[...,None],C(p['socks'])*(.88+.2*((Y/.006)%1<.5))[...,None],img)
    if shoe=='sandal': m=(kd==0)&((Y<.016)|((np.abs(X1-O['footF'][0]-.045)<.012)|(np.abs(X1-O['footF'][0]+.01)<.010))&(Y<ya+.02)); img=np.where(m[...,None],sc_,img)
    # grow colours past the seams
    c8=(np.clip(img,0,1)*255).astype(np.uint8); m=cov.copy()
    for _ in range(5): d=cv2.dilate(c8*m[...,None],np.ones((3,3),np.uint8)); g=cv2.dilate(m,np.ones((3,3),np.uint8)); c8=np.where((m==0)[...,None]&(g[...,None]>0),d,c8); m=g
    c8[m==0]=c8[cov>0].mean(0); c8[:,:S]=(np.clip(AN.face_tex(p,S,girl,who),0,1)*255).astype(np.uint8); cv2.imwrite(OUT+name+'.jpg',c8[...,::-1],[1,90])
    # ---- geometry lists: surface 0 body+clothes, 1 eyes, 2 hair
    out={0:[],1:[],2:[]}
    ao=lambda P:np.ones(len(P))
    def emit(s,P,Nn,U,F4,W,col,cp=None):  # faces of corners [f,4] with uv [f,4,2]
        key=np.stack([F4.ravel(),np.round(U[...,0].ravel()*8192).astype(int),np.round(U[...,1].ravel()*8192).astype(int)],-1); q,ix,inv=np.unique(key,axis=0,return_index=True,return_inverse=True); vi=F4.ravel()[ix]; inv=inv.reshape(-1,4); t=np.concatenate([inv[:,[0,1,2]],inv[:,[0,2,3]]]); t=t[(t[:,0]!=t[:,1])&(t[:,1]!=t[:,2])&(t[:,0]!=t[:,2])]
        out[s].append((P[vi],Nn[vi],U.reshape(-1,2)[ix],np.broadcast_to(col,(len(vi),4)) if np.ndim(col)==1 else col[vi],W[vi],t))
    for P,Fs,U,k,fl in order:
        if k==0: g_=~((hw[Fs]>.75).all(1)); Fs=Fs[g_]; U=U[g_]
        occl=.55+.45*SM(-.05,.25,np.abs(P[:,1]-(neckY-.02))/.10+.0) if k==0 else np.ones(NV); emit(0,P,normals(P,F),U,Fs,WT,np.stack([occl,np.full(NV,fl),np.zeros(NV),np.ones(NV)],-1))
    hq,hf,hu,hn=AN.head(p); hW=np.zeros((len(hq),13)); hW[:,2]=1; hq=toW(hq); t_=np.concatenate([hf[:,[0,1,2]],hf[:,[0,2,3]]]); t_=t_[(t_[:,0]!=t_[:,1])&(t_[:,1]!=t_[:,2])&(t_[:,0]!=t_[:,2])]; HEAD=(hq,hn,hu,np.tile([1.,1.,1.,1.],(len(hq),1)),hW,t_)
    q_=[];qn=[]; M_=20
    for y_ in(neckY-.03,neckY+.01,chin+.05*HA,chin+.24*HA):
        for j in range(M_): a=-j/M_*2*math.pi; q_.append([ncx+nrad*.97*math.cos(a)+.12*(y_-neckY)*.3,y_,nrad*.97*math.sin(a)]); qn.append([math.cos(a),0,math.sin(a)])
    qf=np.array(AN.quads(4,M_))[:,::-1]; nW=np.zeros((80,13)); nW[:,2]=np.repeat([.3,.6,1,1],M_); nW[:,1]=1-nW[:,2]; cN=np.tile([1.,1.,1.,1.],(80,1)); cN[2*M_:3*M_,0]=.35; cN[3*M_:,0]=.2; NECK=(np.array(q_),np.array(qn),np.tile([.004,.5],(80,1)),cN,nW,np.concatenate([qf[:,[0,1,2]],qf[:,[0,2,3]]]))
    white=lambda c:np.array([*c,1.],np.float32)
    # skirts and long robes
    if dress:
        K=36; y1=dress['y'] if dress['y']<1 else 0; yb={'mini':yk+.12*(yh-yk),'knee':yk-.02,'mid':(yk+ya)/2,'long':ya*.75}[dress['len']]; rows=12; P=[];U=[];W=[]; tb=clo[(np.abs(body[:,1]-waist)<.03)&(armw<.3)&(np.arange(NV)<13380)]; a_=np.arctan2(tb[:,2],tb[:,0]); r_=np.hypot(tb[:,0],tb[:,2]); hb=clo[(np.abs(body[:,1]-(yh-.03))<.04)&(armw<.3)&(np.arange(NV)<13380)]; ah=np.arctan2(hb[:,2],hb[:,0]); rh=np.hypot(hb[:,0],hb[:,2]); fl=dress.get('flare',.3)
        for i in range(rows+1):
            u=i/rows; y=waist-.005+(yb-waist)*u
            for j in range(K+1):
                a=j/K*2*math.pi-math.pi; dd=lambda A:np.abs((A-a+math.pi)%(2*math.pi)-math.pi); r0=r_[np.argsort(dd(a_))[:4]].max(); r1=rh[np.argsort(dd(ah))[:4]].max(); r=(r0+.014)*(1-min(1,u*rows/2.5))+max(r1+.016,r0+.014)*min(1,u*rows/2.5); r=r*(1+fl*max(0,u-.12))+.018*u*math.sin(a*dress.get('pleat',9)+math.sin(a*3)*1.2)*dress.get('pl',1)
                P.append([r*math.cos(a)*.98,y+.006*math.sin(a*7),r*math.sin(a)]); U.append([j/K,1-u]); w=np.zeros(13); t=SM(.0,.9,u)*.75; s=.5+.5*np.tanh(math.sin(a)*2.2); w[0]=1-t; w[7]=t*s; w[10]=t*(1-s); W.append(w)
        P=np.array(P);W=np.array(W);U=np.array(U); Fq=np.array([[i*(K+1)+j,(i+1)*(K+1)+j,(i+1)*(K+1)+j+1,i*(K+1)+j+1] for i in range(rows) for j in range(K)]); cent=P*[1,0,1]; Nn=normals(P,Fq); s=np.sign((Nn*cent).sum(1).mean()); 
        if s<0: Fq=Fq[:,::-1]; Nn=-Nn
        col=C(dress.get('c',p['top'])); cc=np.tile(np.array([*col,1.]),(len(P),1)); cc[:,:3]*=(1+.45*fold(P,p['seed']+4))[:,None]
        if 'hem' in dress: cc[P[:,1]<yb+.05,:3]=C(dress['hem'])
        if 'spat' in dress: m=((P[:,1]/.09)%1<.5); cc[m,:3]=C(dress['spat'])
        out.setdefault(3,[]).append((P,Nn,U,cc,W,np.concatenate([Fq[:,[0,1,2]],Fq[:,[0,2,3]]])))
    def solid(P,Fq,col,W=None,b='head'):
        P=np.array(P,float);Fq=np.array(Fq)
        if Fq.shape[1]==3: Fq=np.concatenate([Fq,Fq[:,2:]],1)
        Nn=normals(P,Fq); two=len(np.unique(np.sort(Fq,1),axis=0))<len(Fq)
        if W is None: W=np.zeros((len(P),13)); W[:,BONES.index(b)]=1
        cc=np.tile(np.array([*C(col),1.]),(len(P),1)) if isinstance(col,str) else col
        if two: cc=cc.copy(); cc[:,3]=0
        out.setdefault(3,[]).append((P,Nn,np.zeros((len(P),2)),cc,W,np.concatenate([Fq[:,[0,1,2]],Fq[:,[0,2,3]]])))
    def ringmesh(rs,close=True):   # list of rings of equal length
        n=len(rs[0]); P=[q for r in rs for q in r]; Fq=[[i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j] for i in range(len(rs)-1) for j in range(n)]; return P,Fq
    hsx=HA*.41; 
    def headring(y,g,n=28,dx=0,rx=1.,tilt=0):   # outline of the head at a height, grown by g
        s=HPT[np.abs(HPT[:,1]-y)<.012]; R=[]
        for j in range(n):
            a=-j/n*2*math.pi; d=(s[:,0]-hc[0])*math.cos(a)+s[:,2]*math.sin(a) if len(s) else np.zeros(1); r=(np.max(d) if len(s) else .02)+g; R.append([hc[0]+dx+r*math.cos(a)*rx,y+tilt*math.cos(a)*r,r*math.sin(a)*rx])
        return R
    ht=p.get('hat'); hy=chin+HH*.80
    if ht:
        k,c1=ht[0],ht[1]; c2=ht[2] if len(ht)>2 else c1
        if k in('straw','brim','bowler','top'):
            H={'straw':.10,'brim':.11,'bowler':.12,'top':.20}[k]; w={'straw':.13,'brim':.085,'bowler':.035,'top':.045}[k]; R0=headring(hy,.012); up=[[hc[0]+(q[0]-hc[0])*s,hy+h,q[2]*s] for h,s in((0,1),(H*.55,.97 if k=='top' else .95),(H*.85,.95 if k=='top' else .74),(H,.90 if k=='top' else .40),(H*1.01,.02)) for q in R0]; n=28; rs=[up[i*n:(i+1)*n] for i in range(5)]; solid(*ringmesh(rs),c1); br=lambda e,y:[[hc[0]+(q[0]-hc[0])*(1+e/.1),hy+y+.012*math.cos(j/n*4*math.pi)*(e>0),q[2]*(1+e/.1)] for j,q in enumerate(R0)]; solid(*ringmesh([br(w,-.006),br(w,.004),br(0,.004)]),c1); solid(*ringmesh([br(0,-.008),br(w,-.006)]),c1); solid(*ringmesh([headring(hy+.002,.016),headring(hy+.002,.016)and[[q[0],q[1]+.026,q[2]] for q in headring(hy+.002,.0145)]]),c2)
        elif k in('cap','kufi','fez','beanie','beret','turban'):
            y0=hy-(.03 if k=='beanie' else .0); g=.014 if k!='turban' else .022; R0=headring(y0,g); n=28
            prof={'cap':((0,1),(.05,.98),(.09,.82),(.115,.45),(.12,.02)),'kufi':((0,1),(.06,1),(.075,.92),(.08,.02)),'fez':((0,1),(.06,.93),(.115,.85),(.118,.02)),'beanie':((0,1.02),(.035,1.03),(.036,.98),(.09,.88),(.125,.5),(.135,.02)),'beret':((0,.98),(.02,1.25),(.045,1.3),(.07,1.0),(.08,.02)),'turban':((0,1),(.03,1.13),(.07,1.16),(.11,.95),(.13,.55),(.135,.02))}[k]
            rs=[[[hc[0]+(q[0]-hc[0])*s-(.02 if k=='beret' else 0),y0+h+(.010*math.sin(j/n*2*math.pi*2+h*60) if k=='turban' else 0),q[2]*s+(.02*h/.07 if k=='beret' else 0)] for j,q in enumerate(R0)] for h,s in prof]; solid(*ringmesh(rs),c1)
            if k=='cap': f=[q for q in R0]; P=[];n2=11
            if k=='cap':
                P=[];Fq=[]
                for i in range(12): a=(i/11-.5)*2.2; q=[hc[0]+(hsx+g)*math.cos(a),y0+.006,(HH*.36+g)*math.sin(a)]; P+=[q,[q[0]+.075*math.cos(a*.8),y0-.012,q[2]*1.02]]
                for i in range(11): Fq+=[[2*i,2*i+1,2*i+3,2*i+2],[2*i+2,2*i+3,2*i+1,2*i]]
                solid(P,Fq,c2)
            if k=='fez': solid(*ringmesh([[[hc[0]-.04+.004*math.cos(a),y0+.118-s,.05+.004*math.sin(a)] for a in(0,2,4)] for s in(0,.07)]),c2)
            if k in('beanie',): solid(*ringmesh([[[hc[0]+.028*math.sin(t)*math.cos(-a),y0+.15-.028*math.cos(t),.028*math.sin(t)*math.sin(-a)] for a in np.arange(10)*.628] for t in np.linspace(.1,3.05,7)]),c2)
        elif k=='scarf':  # headscarf framing the face
            P,Nn,cc,Fq=AN.hood(c1); W=np.zeros((len(P),13)); W[:,2]=1; out.setdefault(3,[]).append((toW(P),Nn,np.zeros((len(P),2)),np.c_[cc,np.ones(len(P))],W,np.concatenate([Fq[:,[0,1,2]],Fq[:,[0,2,3]]])))
            nr=[[[ .012+r*math.cos(-a)*.95,neckY-.03+h+.008*math.sin(a*5),r*math.sin(-a)] for a in np.arange(24)/24*2*math.pi] for h,r in((-.060,.125),(-.02,.110),(.02,.092),(.05,.085))]; solid(*ringmesh(nr),c1,None,'torso')
    if 'neck' not in p and not(ht and ht[0]=='scarf') and not p.get('wrap'):   # tidy collar
        cr=lambda f,h:[[ncx+nrad*f*math.cos(a),neckY+h-.012*math.cos(a),nrad*f*math.sin(a)] for a in -np.arange(24)/24*2*math.pi]; solid(*ringmesh([cr(1.75,-.034),cr(1.55,-.012),cr(1.30,.010),cr(1.16,.012),cr(1.10,-.002)]),p.get('collar',p.get('jacket',p.get('vest',p['top'])) if p.get('jacket') else p['top']),None,'torso')
    if 'neck' in p:   # a scarf round the neck
        nr=[[[.006+r*math.cos(-a),neckY-.012+h+.006*math.sin(a*4+h*50),r*math.sin(-a)*1.05] for a in np.arange(24)/24*2*math.pi] for h,r in((-.035,.070),(-.036,.092),(-.012,.100),(.012,.090),(.020,.070))]; solid(*ringmesh(nr),p['neck'],None,'torso'); q=[[.095,neckY-.03,.02],[.10,neckY-.03,.055],[.108,neckY-.20,.075],[.110,neckY-.20,.03]]; solid(q,[[0,1,2,3],[3,2,1,0]],p['neck'],None,'torso')
    if 'apron' in p:
        P=[];Fq=[];n=8
        for i in range(9):
            y=neckY-.10-i/8*(neckY-.10-(yk+.06))
            for j in range(n+1): z=(j/n-.5)*2*(.085 if i<3 else .15); s=clo[(np.abs(body[:,1]-max(y,yh-.05))<.03)&(np.abs(body[:,2]-z)<.04)&(armw<.3)&(np.arange(NV)<13380)]; P.append([(s[:,0].max() if len(s) else .1)+.050+.01*math.sin(j*1.7)*(i/8),y,z])
        Fq=[[i*(n+1)+j,(i+1)*(n+1)+j,(i+1)*(n+1)+j+1,i*(n+1)+j+1] for i in range(8) for j in range(n)]; Fq+=[f[::-1] for f in Fq]; W=np.zeros((len(P),13)); W[:,1]=[SM(yh,yh+.1,q[1]) for q in P]; W[:,0]=1-W[:,1]; solid(P,Fq,p['apron'],W)
    if 'pack' in p:
        bk=clo[(armw<.2)&(body[:,1]>neckY-.30)&(body[:,1]<neckY-.05)&(np.arange(NV)<13380),0].min(); cy=neckY-.19; 
        def rbox(c,s,col,e=.45):
            P=[];n=20;m=12
            for i in range(m+1):
                t=i/m*math.pi
                for j in range(n): a=-j/n*2*math.pi; f=lambda v:math.copysign(abs(v)**e,v); P.append([c[0]+s[0]*f(math.sin(t))*f(math.cos(a)),c[1]-s[1]*f(math.cos(t)),c[2]+s[2]*f(math.sin(t))*f(math.sin(a))])
            solid(P,[[i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j] for i in range(m) for j in range(n)],col,None,'torso')
        rbox((bk-.050,cy,0),(.062,.145,.115),p['pack']); rbox((bk-.112,cy-.045,0),(.030,.070,.080),p.get('pack2',p['pack'])); rbox((bk-.052,cy+.105,0),(.068,.050,.118),p.get('pack2',p['pack']),.5); rbox((bk-.05,cy+.175,0),(.040,.032,.13),'c9a368',.8)
        for s in(-1,1): 
            pts=[(bk+.01,cy+.12),(-.02,neckY-.015),(.055,neckY-.045)]; fx=clo[(armw<.3)&(hw<.12)&(np.arange(NV)<13380)]; P=[]
            for y in np.linspace(neckY-.03,neckY-.27,8): q=fx[(np.abs(fx[:,1]-y)<.03)&(np.abs(fx[:,2]-s*.078)<.03)]; x=(q[:,0].max() if len(q) else .08)+.018; P+=[[x,y,s*.066],[x,y,s*.090]]
            tp_=fx[(np.abs(fx[:,2]-s*.078)<.025)&(fx[:,1]>neckY-.10)]; yt=tp_[:,1].max()+.012 if len(tp_) else neckY; P=[[bk-.01,neckY-.10,s*.066],[bk-.01,neckY-.10,s*.090],[-.03,yt,s*.066],[-.03,yt,s*.090],[.03,yt-.004,s*.066],[.03,yt-.004,s*.09]]+P; Fq=[[2*i,2*i+1,2*i+3,2*i+2] for i in range(len(P)//2-1)]; Fq+=[f[::-1] for f in Fq]; solid(P,Fq,p.get('pack2',p['pack']),None,'torso')
    if p.get('prims'):
        kz=.0092*bk_; tk=(O['uarmF'][1]-O['hip'][1])/54.
        loc={'face':(np.array([hx,chin-.11*HA,0]),np.array([HA/38,HA/35,HA/38])),'hair':(np.array([hx,chin-.11*HA,0]),np.array([HA/38,HA/35,HA/38])),'torso':(O['hip'],np.array([kz*1.06,tk,abs(O['uarmF'][2])*1.0/13.5]))}
        for s_ in 'FB':
            for q_ in('uarm','farm','thigh','shin'): loc[q_+s_]=(O[q_+s_],np.array([kz*.92,.0092,kz*.92]))
        EYEX=[]
        for part_,L_ in p['prims'].items():
            for where in([part_] if part_ in loc else [part_+'F',part_+'B']):
                o_,k_=loc[where]; bn={'face':'head','hair':'head'}.get(where,where); fl_=np.array([1,1,-1.]) if where.endswith('B') and where[0]!='h' else 1.
                for pr in L_:
                    if pr[0] in'eb':
                        c_=o_+np.array(pr[1])*k_*fl_; r_=np.array(pr[2])*k_; col_=pr[3]; e_=1. if pr[0]=='e' else .35; m_=9;n_=14; pw=lambda v:math.copysign(abs(v)**e_,v)
                        solid([[c_[0]+r_[0]*pw(math.sin(a/(m_-1)*math.pi))*pw(math.cos(b_/n_*6.28319)),c_[1]-r_[1]*pw(math.cos(a/(m_-1)*math.pi)),c_[2]-r_[2]*pw(math.sin(a/(m_-1)*math.pi))*pw(math.sin(b_/n_*6.28319))] for a in range(m_) for b_ in range(n_)],AN.quads(m_,n_),col_,None,bn)
                        if bn=='head': EYEX.append((c_,r_,e_))
                    else:
                        A_=o_+np.array(pr[1])*k_*fl_;B_=o_+np.array(pr[2])*k_*fl_; km=float(np.mean(k_)); d_=B_-A_; l_=np.linalg.norm(d_)+1e-6; d_/=l_; u_=np.cross(d_,[0,0,1.] if abs(d_[2])<.9 else [1.,0,0]); u_/=np.linalg.norm(u_); v_=np.cross(d_,u_); R0_,R1_=pr[3]*km,pr[4]*km; P_=[];n_=10
                        for t_,rr in((-R0_*.95,.12*R0_),(-R0_*.7,.72*R0_),(0,R0_),(l_*.33,R0_+(R1_-R0_)*.33),(l_*.66,R0_+(R1_-R0_)*.66),(l_,R1_),(l_+R1_*.7,.7*R1_),(l_+R1_,.05*R1_)):
                            for b_ in range(n_): a=b_/n_*6.28319; P_.append(A_+d_*t_+(u_*math.cos(a)+v_*math.sin(a))*rr)
                        P_=np.array(P_); P_[:,2]=(P_[:,2]-(A_[2]+B_[2])/2)*pr[6]+(A_[2]+B_[2])/2; solid(P_,[f[::-1] for f in AN.quads(8,n_)],pr[5],None,bn)
    if p.get('nemes'):
        P,Nn,cc,Fq=AN.hood(p['nemes'][0],True); st_=(np.floor(P[:,1]*11)%2<.5); cc[st_]=C(p['nemes'][1]); W=np.zeros((len(P),13)); W[:,2]=1; P=P.copy(); P[:,2]*=1+.30*SM(.75,.05,P[:,1]); out.setdefault(3,[]).append((toW(P),Nn,np.zeros((len(P),2)),np.c_[cc,np.ones(len(P))],W,np.concatenate([Fq[:,[0,1,2]],Fq[:,[0,2,3]]])))
        for s_ in(-1,1):
            for i in range(7): y_=neckY+.05-i*.030; c_=np.array([.075*bk_+.02,y_,s_*.105*bk_]); solid([[c_[0]+.022*math.cos(b_),c_[1]+h_,c_[2]+.042*math.sin(-b_)] for h_ in(-.016,.016) for b_ in np.arange(10)*.628],AN.quads(2,10),p['nemes'][i%2],None,'torso')
    if p.get('cape'):
        nr_c=16;K_=17;P=[];W=[]; sw=abs(O['uarmF'][2])*1.12; yb_=ya*1.3; yt_=neckY-.01
        bx=clo[(armw<.3)&(np.arange(NV)<13380)]
        for i in range(nr_c):
            u=i/(nr_c-1); y_=yt_+(yb_-yt_)*u; s_=bx[np.abs(bx[:,1]-max(y_,yh-.06))<.03]; xb=(s_[:,0].min() if len(s_) else -.12)-.030-.16*u**1.3
            for j in range(K_): z_=(j/(K_-1)-.5)*2; w_=sw*(.92+.75*u); P.append([xb+.055*abs(z_)**2.2*(1-u)+.022*math.sin(z_*9)*u,y_-.010*(j%2)*(i==nr_c-1)*3,z_*w_]); q=np.zeros(13); q[1]=1-SM(.1,.6,u)*.8; q[0]=1-q[1]; W.append(q)
        Fq=np.array(AN.quads(nr_c,K_,False)); P=np.array(P);W=np.array(W); cc=np.tile(np.array([*C(p['cape']),1.]),(len(P),1)); cc[-K_:,:3]=cc[-K_:,:3]*.6; N_=normals(P,Fq); sg_=np.sign(N_[:,0].mean()); Fq=Fq if sg_<0 else Fq[:,::-1]; out.setdefault(3,[]).append((P,-N_*sg_,np.zeros((len(P),2)),cc,W,np.concatenate([Fq[:,[0,1,2]],Fq[:,[0,2,3]]])))
        solid(*ringmesh([[[ncx+nrad*f*math.cos(a),neckY+h,nrad*f*math.sin(a)*1.1] for a in -np.arange(20)/20*2*math.pi] for f,h in((2.0,-.05),(1.9,-.01),(1.45,.03),(1.5,.085),(1.35,.07))]),p['cape'],None,'torso')
    if p.get('glow'):
        P=[];Fq=[]
        for s_ in(-1,1):
            o_=len(P); pts=[(0,0)]+[(math.cos(a)*.088,math.sin(a)*(.050 if math.sin(a)<0 else .034)) for a in np.arange(18)/18*6.28319]
            for x_,y_ in pts:
                z_=s_*(.160+x_); yy=.385+y_+x_*.42; X_=max(float(AN.surf(math.atan2(z_,.36),yy)[0])+.010,0)*HA+hx
                for c_,r_,e_ in(EYEX if p.get('prims') else []):
                    d1=abs(yy*HA+chin-c_[1])/r_[1]; d2=abs(z_*HA-c_[2])/r_[2]; q=1-(d1**2+d2**2 if e_==1 else max(d1,d2)**8)
                    if q>0: X_=max(X_,c_[0]+r_[0]*(q**.5 if e_==1 else 1)+.008)
                P.append([X_+.004,yy*HA+chin,z_*HA])
            Fq+=[[o_,o_+1+i,o_+1+(i+1)%18] if s_<0 else [o_,o_+1+(i+1)%18,o_+1+i] for i in range(18)]
        P=np.array(P); W=np.zeros((len(P),13)); W[:,2]=1; out[1].append((P,np.tile([1.,0,0],(len(P),1)),np.zeros((len(P),2)),np.ones((len(P),4)),W,np.array(Fq)))
    H=AN.hair(p,girl)
    if H.n:
        P=toW(np.concatenate(H.P)); Nn=np.concatenate(H.N); cc=np.c_[np.concatenate(H.C),np.ones(H.n)]; Fq=np.array(H.F); W=np.zeros((H.n,13)); lw=SM(neckY+.03,neckY-.12,P[:,1])*(P[:,0]<hc[0]+.02); W[:,2]=1-lw*.5; W[:,1]=lw*.5; out[2].append((P,Nn,np.zeros((H.n,2)),cc,W,np.concatenate([Fq[:,[0,1,2]],Fq[:,[0,2,3]]])))
    out['add']=[HEAD,NECK]
    glb(name,out,O,hero); json.dump({'o':{k:[round(float(x),4) for x in v] for k,v in O.items()},'top':round(float(top),3),'hero':hero},open(OUT+name+'.json','w'))
    print(name,'verts',{k:sum(len(x[0]) for x in v) for k,v in out.items() if k!='add'},'tris',{k:sum(len(x[5]) for x in v) for k,v in out.items() if k!='add'},'height',round(float(top),2),flush=True)
def glb(name,out,O,hero):
    bin_=b'';acc=[];bv=[]
    def add(a,tp,ct,tgt_=None,mm=False):
        nonlocal bin_
        a=np.ascontiguousarray(a); 
        while len(bin_)%4: bin_+=b'\0'
        bv.append({'buffer':0,'byteOffset':len(bin_),'byteLength':a.nbytes,**({'target':tgt_} if tgt_ else {})}); bin_+=a.tobytes(); d={'bufferView':len(bv)-1,'componentType':ct,'count':len(a),'type':tp}
        if mm: d['min']=a.min(0).tolist();d['max']=a.max(0).tolist()
        acc.append(d); return len(acc)-1
    prims=[];mats=[]
    for s,nm in((0,'body'),(1,'eye'),(2,'hair'),(3,'extra')):
        if not out.get(s): continue
        P,N,U,Cc,W,F=[],[],[],[],[],[];b=0
        for p,n,u,c,w,f in out[s]: P.append(p);N.append(n);U.append(u);Cc.append(c);W.append(w);F.append(f+b);b+=len(p)
        P,N,U,Cc,W,F=[np.concatenate(x) for x in(P,N,U,Cc,W,F)]
        keep=np.unique(F); re=np.zeros(len(P),int); re[keep]=np.arange(len(keep)); P,N,U,Cc,W=P[keep],N[keep],U[keep],Cc[keep],W[keep]; F=re[F]
        if s==0:
            P,N,U,Cc,W,F=slim(P,N,U,Cc,W,F,.34 if hero else .20)
            for p,n,u,c,w,f in out['add']: b=len(P); P,N,U,Cc,W,F=np.concatenate([P,p]),np.concatenate([N,n]),np.concatenate([U,u]),np.concatenate([Cc,c]),np.concatenate([W,w]),np.concatenate([F,f+b])
        ix=np.argsort(-W,1)[:,:4]; w=np.take_along_axis(W,ix,1); w/=w.sum(1,keepdims=True); U=np.c_[U[:,0],1-U[:,1]]; N=N/np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-9)
        prims.append({'attributes':{'POSITION':add(P.astype(np.float32),'VEC3',5126,34962,True),'NORMAL':add(N.astype(np.float32),'VEC3',5126,34962),'TEXCOORD_0':add(U.astype(np.float32),'VEC2',5126,34962),'COLOR_0':add((np.clip(Cc,0,1)*65535).astype(np.uint16),'VEC4',5123,34962),'JOINTS_0':add(ix.astype(np.uint8),'VEC4',5121,34962),'WEIGHTS_0':add(w.astype(np.float32),'VEC4',5126,34962)},'indices':add(F.astype(np.uint32).ravel()[:,None],'SCALAR',5125,34963),'material':len(mats)}); acc[prims[-1]['attributes']['COLOR_0']]['normalized']=True; mats.append({'name':nm})
    ibm=np.array([[1,0,0,0,0,1,0,0,0,0,1,0,*(-O[b]),1] for b in BONES],np.float32); ib=add(ibm,'MAT4',5126); nodes=[{'name':'body','mesh':0,'skin':0},{'name':'rig','children':[2]}]
    for i,b in enumerate(BONES): t=O[b]-(O[BONES[PAR[i]]] if PAR[i]>=0 else 0); ch=[2+j for j in range(13) if PAR[j]==i]; nodes.append({'name':b,'translation':[float(x) for x in t],**({'children':ch} if ch else {})})
    js=json.dumps({'asset':{'version':'2.0'},'scene':0,'scenes':[{'nodes':[1,0]}],'nodes':nodes,'meshes':[{'name':'body','primitives':prims}],'materials':mats,'skins':[{'inverseBindMatrices':ib,'joints':list(range(2,15)),'skeleton':2}],'accessors':acc,'bufferViews':bv,'buffers':[{'byteLength':len(bin_)}]}).encode(); js+=b' '*(-len(js)%4); bin_+=b'\0'*(-len(bin_)%4)
    open(OUT+name+'.glb','wb').write(struct.pack('<III',0x46546C67,2,12+8+len(js)+8+len(bin_))+struct.pack('<II',len(js),0x4E4F534A)+js+struct.pack('<II',len(bin_),0x004E4942)+bin_)
def slim(P,N,U,Cc,W,F,k):   # fewer triangles for people in the crowd, but not in the face
    import bpy
    bpy.ops.wm.read_factory_settings(use_empty=True); key,first,inv=np.unique(np.round(P*20000).astype(int),axis=0,return_index=True,return_inverse=True); inv=inv.ravel(); f=inv[F]; ok=(f[:,0]!=f[:,1])&(f[:,1]!=f[:,2])&(f[:,0]!=f[:,2]); f=f[ok]; Fo=F[ok]; me=bpy.data.meshes.new('m'); me.from_pydata(P[first].tolist(),[],f.tolist()); 
    if len(me.polygons)!=len(f): me.validate()
    u=me.uv_layers.new(name='u'); L=np.zeros(len(me.loops)*2); 
    fv=np.array([p.vertices[:] for p in me.polygons]); lk={tuple(a):b for a,b in zip(map(tuple,f),Fo)}; q=np.concatenate([U[lk[tuple(a)]] for a in fv]); u.data.foreach_set('uv',q.ravel()); o=bpy.data.objects.new('m',me); bpy.context.scene.collection.objects.link(o); vg=o.vertex_groups.new(name='h'); hw=W[first][:,2]; [vg.add([i],float(1-min(1,hw[i]*.75)),'REPLACE') for i in range(len(first))]; md=o.modifiers.new('d','DECIMATE'); md.ratio=k; d=o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh(); d.calc_loop_triangles(); vp=np.array([v.co[:] for v in d.vertices]); ul=d.uv_layers[0].data; T=np.array([t.loops[:] for t in d.loop_triangles]); vi=np.array([l.vertex_index for l in d.loops]); uv=np.array([x.uv[:] for x in ul]); kk=np.c_[vi,np.round(uv*8192).astype(int)]; _,fi,iv=np.unique(kk,axis=0,return_index=True,return_inverse=True); iv=iv.ravel(); nP=vp[vi[fi]]; nU=uv[fi]; nF=iv[T]
    # look normals, colours and weights up from the full mesh, matching by picture position too
    t=cKDTree(np.c_[P,U*.6]); _,j=t.query(np.c_[nP,nU*.6]); return nP,N[j],nU,Cc[j],W[j],nF
