import sys,json,math,os,heapq; sys.path.insert(0,'/home/claude/art'); from lib import *
W='/home/claude/MidnightSouvenirs/world/'; N=601; S=1.5; HALF=450.; X,Z=np.meshgrid(np.arange(N)*S-HALF,np.arange(N)*S-HALF); PI=math.pi
sm=lambda a,b,x:np.clip((x-a)/(b-a),0,1)**2*(3-2*np.clip((x-a)/(b-a),0,1)); KIT={}
for f in os.listdir(W):
    if f.startswith('kit') and f.endswith('.json') and f!='kit_mats.json': KIT.update({k:dict(v,file=f[:-5]) for k,v in json.load(open(W+f)).items()})
class Land:
    def __init__(s,id,seed,H): s.id=id; s.R=np.random.default_rng(seed); s.H=H.astype(np.float64); s.pl=[]; s.veg={}; s.decks=[]; s.PH={}; s.pathm=np.zeros((N,N),np.float32); s.pave=[]; s.foes=[]; s.coins=[]; s.gems=[]; s.D={'finds':[],'trials':[],'folk':[]}; s.keep=[]; s.town=[]; s.rs=seed
    def hs(s,x,z):
        u=min(max((x+HALF)/S,0),N-1.001);v=min(max((z+HALF)/S,0),N-1.001); i,j=int(u),int(v); a,b=u-i,v-j; H=s.H; return float((H[j,i]*(1-a)+H[j,i+1]*a)*(1-b)+(H[j+1,i]*(1-a)+H[j+1,i+1]*a)*b)
    def flat(s,x0,x1,z0,z1,y=None,b=20):
        if y is None: y=s.hs((x0+x1)/2,(z0+z1)/2)
        q=np.hypot(np.maximum(np.maximum(x0-X,X-x1),0),np.maximum(np.maximum(z0-Z,Z-z1),0)); k=1-sm(0,b,q); s.H=s.H*(1-k)+y*k
    def disc(s,x,z,r,y=None,b=14): 
        if y is None: y=s.hs(x,z)
        k=1-sm(r,r+b,np.hypot(X-x,Z-z)); s.H=s.H*(1-k)+y*k
    def carve(s,pts,w,depth,bank=10):   # river bed
        q=curve(np.array(pts,float),10,False); d=np.full((N,N),1e9)
        for a in q[::2]: d=np.minimum(d,np.hypot(X-a[0],Z-a[1]))
        k=1-sm(w,w+bank,d); s.H=s.H*(1-k)+depth*k; s.river=d
    def path(s,name,pts,wide=2.6,smooth=31,level=None):
        q=curve(np.array(pts,float),8,False); dd=[q[0]]
        for a in q[1:]:
            while np.hypot(*(a-dd[-1]))>1.4: dd.append(dd[-1]+(a-dd[-1])/np.hypot(*(a-dd[-1]))*1.4)
        dd=np.array(dd); hh=np.array([s.hs(*a) for a in dd]); k=np.ones(smooth)/smooth; hp=np.convolve(np.pad(hh,smooth//2,'edge'),k,'valid')[:len(hh)]; hp=np.maximum(hp,1.0)
        for _ in range(4):    # never steeper than a person can walk
            for i in range(1,len(hp)): hp[i]=min(max(hp[i],hp[i-1]-.85),hp[i-1]+.85)
            for i in range(len(hp)-2,-1,-1): hp[i]=min(max(hp[i],hp[i+1]-.85),hp[i+1]+.85)
        num=np.zeros((N,N));den=np.zeros((N,N));near=np.full((N,N),99.)
        for (x,z),y in zip(dd,hp):
            i=int((x+HALF)/S);j=int((z+HALF)/S);w=8;a0,a1,b0,b1=max(0,j-w),min(N,j+w+1),max(0,i-w),min(N,i+w+1)
            if a0>=a1 or b0>=b1: continue
            dist=np.hypot(X[a0:a1,b0:b1]-x,Z[a0:a1,b0:b1]-z); g=np.exp(-(dist/1.9)**2); num[a0:a1,b0:b1]+=g*y; den[a0:a1,b0:b1]+=g; near[a0:a1,b0:b1]=np.minimum(near[a0:a1,b0:b1],dist)
        t=num/np.maximum(den,1e-9); k=1-sm(wide,wide+5,near); s.H=np.where(den>1e-6,s.H*(1-k)+t*k,s.H); s.pathm=np.maximum(s.pathm,(1-sm(wide*.58,wide*1.15,near)).astype(np.float32)); s.PH[name]=[[round(float(a[0]),1),round(float(a[1]),1)] for a in dd[::3]]
    def put(s,k,x,z,yaw=0,sc=1.,y=None): 
        assert k in KIT,k
        s.pl.append([k,round(float(x),2),round(s.hs(x,z) if y is None else y,2),round(float(z),2),round(yaw,3),round(sc,2)])
    def row(s,ks,x,z,yaw,gap=1.6,w={}):   # houses side by side; the row runs to the right of the way they face
        r=(math.cos(yaw),-math.sin(yaw)); u=0
        for k in ks:
            if isinstance(k,(int,float)): u+=k; continue
            b=max((q[3] for q in KIT[k]['solid'] if q[0]=='box'),default=3); s.put(k,x+r[0]*(u+b),z+r[1]*(u+b),yaw); u+=2*b+gap
        return u
    def pavebox(s,x0,x1,z0,z1): s.pave.append((x0,x1,z0,z1))
    def lamps(s,k,pts,yaw=0): [s.put(k,x,z,yaw) for x,z in pts]
    def solids(s):
        for p in s.pl:
            K=KIT[p[0]]; c,sn=math.cos(p[4]),math.sin(p[4])
            for q in K['solid']:
                x=p[1]+(q[1]*c+q[2]*sn)*p[5]; z=p[3]+(-q[1]*sn+q[2]*c)*p[5]; yield (q[0],x,z,q[3]*p[5],(q[4] if q[0]=='box' else 0)*p[5],p[4],p[2]+q[-1]*p[5],p[0])
    def grid(s):
        n=450; c=2.; xs=np.arange(n)*c-HALF+1; gx,gz=np.meshgrid(xs,xs); hh=cv2.remap(s.H.astype(np.float32),((gx+HALF)/S).astype(np.float32),((gz+HALF)/S).astype(np.float32),cv2.INTER_LINEAR); smp=lambda ox,oz:cv2.remap(s.H.astype(np.float32),((gx+ox+HALF)/S).astype(np.float32),((gz+oz+HALF)/S).astype(np.float32),cv2.INTER_LINEAR); sl=np.max([np.hypot(smp(ox+.7,oz)-smp(ox-.7,oz),smp(ox,oz+.7)-smp(ox,oz-.7))/1.4 for ox,oz in((0,0),(.6,.6),(-.6,.6),(.6,-.6),(-.6,-.6))],0)
        g=np.zeros((n,n),np.uint8); pm=cv2.remap(s.pathm,((gx+HALF)/S).astype(np.float32),((gz+HALF)/S).astype(np.float32),cv2.INTER_LINEAR); g[pm>.3]=3; g[hh<-.5]=2; g[(sl>.98)&(hh>-1)&~((pm>.55)&(sl<1.5))]=1
        for p in s.PH.values():
            last=None
            for a,b in zip(p,p[1:]):
                for u in np.linspace(0,1,8):
                    i=int((a[0]+(b[0]-a[0])*u+HALF)/c); j=int((a[1]+(b[1]-a[1])*u+HALF)/c)
                    for jj,ii in ((j,i),(j,last[1]),(last[0],i)) if last else ((j,i),):
                        if 0<=ii<n and 0<=jj<n and g[jj,ii]==1: g[jj,ii]=3
                    last=(j,i)
        dk=np.zeros((n,n),bool); base=hh.copy()
        for p in s.pl:
            cs,sn=math.cos(p[4]),math.sin(p[4])
            for q in KIT[p[0]].get('plat',[]):
                x=p[1]+(q[0]*cs+q[1]*sn)*p[5]; z=p[3]+(-q[0]*sn+q[1]*cs)*p[5]; u=(gx-x)*cs-(gz-z)*sn; v=(gx-x)*sn+(gz-z)*cs; top=p[2]+max(q[4],q[5]); m=(abs(u)<q[2]*p[5])&(abs(v)<q[3]*p[5]); m&=(top-base<3)|(base<2) if p[0] not in('mpyramid','mtemple') else (abs(u)<4.2); g[m]=3; dk|=m
        for d in s.decks:
            a=np.array(d[:2]);b=np.array(d[2:4]); L=np.hypot(*(b-a)); e=(b-a)/L; u=(gx-a[0])*e[0]+(gz-a[1])*e[1]; v=-(gx-a[0])*e[1]+(gz-a[1])*e[0]; m=(u>-1.5)&(u<L+1.5)&(abs(v)<1.5); g[m]=3; dk|=m
        for t,x,z,a,b,yaw,top,nm in s.solids():
            i0=int((x+HALF)/c); j0=int((z+HALF)/c); R=int((max(a,b)*1.5+2)/c)+1; J=slice(max(0,j0-R),min(n,j0+R+1)); I=slice(max(0,i0-R),min(n,i0+R+1)); dx=gx[J,I]-x;dz=gz[J,I]-z
            if t=='cyl': m=np.hypot(dx,dz)<a+.75
            else: cs,sn=math.cos(yaw),math.sin(yaw); u=dx*cs-dz*sn; v=dx*sn+dz*cs; m=(abs(u)<a+.75)&(abs(v)<b+.75)
            m&=(base[J,I]<top)&~((dk[J,I])&(top-base[J,I]<0)); q=g[J,I]; q[m&~(dk[J,I]&(nm in('mpyramid','mtemple')))]=1
        for k in('palm','tree','pine','sakura','autumn','cypress','rock1'):
            for v in s.veg.get(k,[]):
                i=int((v[0]+HALF)/c);j=int((v[2]+HALF)/c)
                if g[j,i]!=3 and k=='rock1': g[j,i]=1
        return g,n,c
    def route(s,g,n,a,b):
        ij=lambda p:(min(n-1,max(0,int((p[1]+HALF)/2))),min(n-1,max(0,int((p[0]+HALF)/2)))); A,B=ij(a),ij(b)
        def near(q):
            best=None
            for r in range(5):
                for j in range(q[0]-r,q[0]+r+1):
                    for i in range(q[1]-r,q[1]+r+1):
                        if 0<=j<n and 0<=i<n and g[j,i]!=1: return (j,i)
            return q
        A,B=near(A),near(B); Q=[(0,A)]; D={A:0}; w={0:1.,2:3.,3:.7}
        while Q:
            d,q=heapq.heappop(Q)
            if q==B: return d*2
            if d>D[q]: continue
            for dj,di in((1,0),(-1,0),(0,1),(0,-1),(1,1),(1,-1),(-1,1),(-1,-1)):
                r=(q[0]+dj,q[1]+di)
                if 0<=r[0]<n and 0<=r[1]<n and g[r]!=1 and (not(dj and di) or (g[q[0]+dj,q[1]]!=1 and g[q[0],q[1]+di]!=1)):
                    e=d+w[int(g[r])]*(1.414 if dj and di else 1)
                    if e<D.get(r,1e9): D[r]=e; heapq.heappush(Q,(e,r))
        return None
    def clear(s,x,z,r=0):
        for p in s.pl:
            K=KIT[p[0]]; e=max([max(q[3],q[4] if q[0]=='box' else 0)*p[5]+max(abs(q[1]),abs(q[2])) for q in K['solid']]+[max(q[2],q[3])*p[5]+max(abs(q[0]),abs(q[1])) for q in K.get('plat',[])]+[1.])
            if math.hypot(x-p[1],z-p[3])<e*1.05+r: return False
        return True
    def scatter(s,k,n,cond,gap,sc=(.75,1.35),r=1.5,lift=0):
        R=s.R; sl=np.hypot(*np.gradient(s.H,S)); s.veg.setdefault(k,[]); cell={}; t=0; c=0
        while c<n and t<n*40:
            t+=1; x,z=R.uniform(-438,438,2); i,j=int((x+HALF)/S),int((z+HALF)/S); h=s.H[j,i]
            if s.pathm[j,i]>.02 or not cond(x,z,h,sl[j,i]) or any(a-1<x<b+1 and c0-1<z<d+1 for a,b,c0,d in s.pave) or any(math.hypot(x-a,z-b)<q+r for a,b,q in s.keep): continue
            kk=(int(x//gap),int(z//gap))
            if any(math.hypot(x-a,z-b)<gap for di in(-1,0,1) for dj in(-1,0,1) for a,b in cell.get((kk[0]+di,kk[1]+dj),[])): continue
            if not s.clear(x,z,r): continue
            cell.setdefault(kk,[]).append((x,z)); c+=1; s.veg[k].append([round(x,1),round(float(s.hs(x,z))+lift,2),round(z,1),round(R.uniform(0,6.28),2),round(R.uniform(*sc),2)])
    def plant(s,k,pts,sc=1.): s.veg.setdefault(k,[]).extend([[round(x,1),round(s.hs(x,z),2),round(z,1),round(x*1.7%6,2),sc] for x,z in pts])
    def pack(s,x,z,n,rad,kinds):
        for i in range(n):
            for t in range(40):
                a=s.R.uniform(0,6.28);q=s.R.uniform(1.5,rad);u,v=x+math.cos(a)*q,z+math.sin(a)*q
                if s.hs(u,v)>.4 and s.clear(u,v,.6): s.foes.append([kinds[int(s.R.integers(len(kinds)))],round(u,1),round(v,1)]); break
    def along(s,name,ts,n,kinds):
        for t in ts: a=s.PH[name][int(t*(len(s.PH[name])-1))]; s.pack(a[0],a[1],n,4,kinds)
    def find(s,id,name,at,guide,slot,holder=None,text=''): 
        s.keep.append((*at,4)); s.D['finds'].append({'id':id,'name':name,'at':at,'slot':slot,'guide':guide,'text':text}); s.put(holder or('altar' if slot<3 else 'chest'),*at,s.R.uniform(-.5,.5)*0)
    def trial(s,kind,name,at,foes=(),**k): s.keep.append((*at,13)); s.D['trials'].append(dict(kind=kind,name=name,at=at,**k)); kind in('seal','wave') and s.put('seal',*at); foes and s.pack(*at,foes[0],9,foes[1]); kind=='seal' and s.foes.append(['big',at[0]+4,at[1]+5])
    def way(s,x0,z0,x1,z1,arch=0,k='bridge'):
        a,b=s.hs(x0,z0)+.05,s.hs(x1,z1)+.05; LL=math.hypot(x1-x0,z1-z0); n=max(1,round(LL/10)); yaw=-math.atan2(z1-z0,x1-x0)
        for i in range(n): t=(i+.5)/n; s.pl.append([k,round(x0+(x1-x0)*t,2),round(a+(b-a)*t+arch*math.sin(PI*t),2),round(z0+(z1-z0)*t,2),round(yaw,3),1.,round(LL/n/10,3),round(math.atan2((b-a)/LL+arch*PI/LL*math.cos(PI*t),1),3)])
        s.decks.append([x0,z0,x1,z1,a,b,arch,1.6])
    def folkto(s,q): [s.person(m,x,z,s.R.uniform(0,6),say) for m,x,z,say in q]
    def person(s,model,x,z,yaw=0,say=None): s.D['folk'].append([model,x,z,yaw,say or []])
    def money(s,per=14,extra=()):
        for n,p in s.PH.items():
            step=max(6,int(per/4.2*1.0)); L=len(p)
            i=4
            while i<L-3:
                run=int(s.R.integers(3,6)); off=s.R.uniform(-1.3,1.3)
                for k in range(run):
                    if i+k<L: x,z=p[i+k]; s.coins.append([round(x+off,1),round(z+off*.6,1)])
                i+=run+int(s.R.integers(2,5))
        for f in s.D['finds']: s.coins+=[[round(f['at'][0]+2.6*math.cos(a),1),round(f['at'][1]+2.6*math.sin(a),1)] for a in np.arange(0,6.2,1.05)]
        for x,z,n,r in extra: s.coins+=[[round(x+r*math.cos(a*2*PI/n),1),round(z+r*math.sin(a*2*PI/n),1)] for a in range(n)]
    def save(s,**meta):
        d=W+s.id+'/'; os.makedirs(d,exist_ok=True); s.H=cv2.GaussianBlur(s.H.astype(np.float32),(0,0),.6)
        ax,az,ar=meta['arena'][:3]; deco={'norway':('iceA','iceB'),'brazil':('shroom','stela' if 0 else 'shroom'),'egypt':('pcolumn','obelisk' if 0 else 'pcolumn'),'baghdad':('pillar','pots'),'florence':('statue','statue'),'mexico':('stela','jaguar_s'),'japan':('stonelamp','stonelamp'),'london':('lamppost','phonebox'),'home':('pillar','iceA' if 0 else 'pillar')}.get(s.id)
        if deco:
            for i in range(20):
                a=i*2*PI/20; k=deco[(i//2)%2] if i%2 else 'brazierlit'; x,z=ax+math.cos(a)*(ar+2.4),az+math.sin(a)*(ar+2.4)
                if s.pathm[min(N-1,int((z+HALF)/S)),min(N-1,int((x+HALF)/S))]<.25 and s.clear(x,z,1): s.put(k,x,z,-a-PI/2,1.25 if k!='pcolumn' else .8)
        for p in s.pl:
            if p[0] in('altar','chest','tablet','seal','slab','brazier'): p[2]=round(s.hs(p[1],p[3]),2) if 'yfix' not in p else p[2]
        H=np.clip(s.H,-30,140); (np.round((H+40)*200)).astype('<u2').tofile(d+'height.bin'); s.H=np.round((H+40)*200)/200-40
        g_,n_,c_=s.grid(); g_.tofile(d+'nav.bin'); gy,gx=np.gradient(H,S); sl=np.hypot(gx,gy); M=1024; up=lambda a:cv2.resize(a.astype(np.float32),(M,M),interpolation=cv2.INTER_CUBIC); hu,su,pu=up(H),up(sl),up(s.pathm); nn=fbm(M,M,60,4,.6,30)-.5
        gf=meta.pop('grassf',lambda x,z,h:np.clip((h-2.0+nn*2.4)/.9,0,1)); XX,ZZ=np.meshgrid(np.linspace(-HALF,HALF,M),np.linspace(-HALF,HALF,M)); grass=np.clip(gf(XX,ZZ,hu),0,1); rock=np.clip((su-meta.pop('rockat',.82)+nn*.35)/.22,0,1); pv=np.zeros((M,M),np.float32)
        for x0,x1,z0,z1 in s.pave: pv=np.maximum(pv,np.clip(np.minimum(np.minimum(XX-x0,x1-XX),np.minimum(ZZ-z0,z1-ZZ))/.9+.5+nn*.6,0,1))
        pa=np.clip(pu*1.25+nn*.35*(pu>.05),0,1); grass*=1-rock; pa*=1-pv; grass*=(1-pa)*(1-pv); rock*=(1-pa)*(1-pv); cv2.imwrite(d+'splat.png',(np.clip(np.dstack([pa,rock,grass,1-pv*.999]),0,1)*255).astype(np.uint8))
        c=lambda h:np.array([int(h[i:i+2],16) for i in(0,2,4)],np.float32)/255; mc=meta.pop('mapcols',['6fd0d8','2b6f97','ecd9a4','86b866','9c9288','c99a63','d98f66']); q=640; hm=cv2.resize(H,(q,q)); G=cv2.resize(np.dstack([pa,rock,grass,pv]),(q,q)); k=np.clip((hm+7)/7,0,1)[...,None]; im=c(mc[1])*(1-k)+c(mc[0])*k; L=np.ones((q,q,3),np.float32)*c(mc[2])
        for ch,cc in((2,3),(1,4),(0,5),(3,6)): L=L*(1-G[...,ch:ch+1])+c(mc[cc])*G[...,ch:ch+1]
        L*=np.clip(1-(cv2.Sobel(hm,cv2.CV_32F,1,0)+cv2.Sobel(hm,cv2.CV_32F,0,1))*.045,.55,1.35)[...,None]; im=np.where((hm>0)[...,None],L,im).copy(); cn,_=cv2.findContours((hm>0).astype(np.uint8),cv2.RETR_LIST,cv2.CHAIN_APPROX_NONE); cv2.drawContours(im,cn,-1,(.35,.24,.16),2,cv2.LINE_AA)
        for t,x,z,a,b,yaw,top,nm in s.solids():
            if t=='box' and a>1.8 and b>1.5 and top-s.hs(x,z)>2 and abs(x)<440: cv2.fillPoly(im,[cv2.boxPoints((((x+HALF)/900*q,(z+HALF)/900*q),(2*a/900*q,2*b/900*q),-math.degrees(yaw))).astype(np.int32)],c('8a4634').tolist(),cv2.LINE_AA)
        cv2.imwrite(d+'map.png',(np.clip(im,0,1)[...,::-1]*255).astype(np.uint8))
        used=sorted({KIT[p[0]]['file'] for p in s.pl}|{'kit_common','kit'}); D=dict(s.D,id=s.id,half=HALF,n=N,step=S,place=s.pl,veg=s.veg,decks=s.decks,foes=s.foes,coins=[a for a in s.coins if abs(a[0])<440 and abs(a[1])<440],gems=s.gems,town=s.town,kits=used,**meta)
        # ---- can you walk to everything?
        st=meta['start']; bad=[]; tot=0
        chk=[('bed',meta['bed'][:2]),('arena',meta['arena'][:2]),('secret',meta['secret']['enter']),('secretexit',meta['secret']['exit'])]+[('trial '+t['name'],t['at']) for t in s.D['trials']]+[(f['id'],f['at']) for f in s.D['finds']]+[('guide '+f['id'],f['guide']['at']) for f in s.D['finds'] if f.get('guide')]+[('errand '+f['id'],e) for f in s.D['finds'] for e in (f.get('guide') or {}).get('spots',[])]+[('spot '+t['name'],e) for t in s.D['trials'] for e in t.get('spots',[])]+[('gem',g) for g in s.gems]
        for n,a in chk:
            r=s.route(g_,n_,st,a)
            if r is None: bad.append((n,a,round(s.hs(*a),1)))
            else: tot=max(tot,r)
        json.dump(D,open(d+'place.json','w'),separators=(',',':'),default=float); print(s.id,'objects',len(s.pl),'plants',{k:len(v) for k,v in s.veg.items()},'foes',len(s.foes),'coins',len(D['coins']),'gems',len(s.gems),'furthest walk',int(tot),'m','| CANNOT REACH' if bad else '| all reachable',bad,flush=True)
