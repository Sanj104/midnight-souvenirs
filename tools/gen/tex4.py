# natural surfaces: worn stone, real soil, weathered wood. Everything tiles.
import numpy as np,cv2,sys
W='/home/claude/MidnightSouvenirs/world/'; OLD='/home/claude/texold/'; S=1024
C=lambda h:np.array([int(h[i:i+2],16) for i in(0,2,4)],np.float32)/255
fx=np.fft.fftfreq(S)*S; FX,FY=np.meshgrid(fx,fx)
def pn(beta=1.6,lo=2,hi=512,seed=0,ax=1.,ay=1.):
    r=np.random.default_rng(seed); f=np.hypot(FX*ax,FY*ay); f[0,0]=1; a=f**(-beta/2-.5)*(f>=lo)*(f<=hi); n=np.fft.ifft2(np.fft.fft2(r.standard_normal((S,S)))*a).real; n-=n.mean(); return (n/n.std()).astype(np.float32)
u01=lambda n,k=2.2:np.clip(n/(2*k)+.5,0,1)
def light(h,k=1.):  # sun from the upper left
    gx=np.roll(h,-1,1)-np.roll(h,1,1); gy=np.roll(h,-1,0)-np.roll(h,1,0); return np.clip(1-(gx*.75+gy)*k,.35,1.65)[...,None]
def sv(n,a,q=91): cv2.imwrite(W+n+'.jpg',(np.clip(a,0,1)[...,::-1]*255).astype(np.uint8),[1,q])
mix=lambda a,b,t:a*(1-t[...,None])+b*t[...,None]
blur=lambda a,s:cv2.GaussianBlur(np.pad(a,((40,40),(40,40)),'wrap'),(0,0),s)[40:-40,40:-40]
def wline(img,x,y,dx,dy,c,w):
    for ox in((0,S) if x<60 else ((0,-S) if x>S-60 else (0,))):
        for oy in((0,S) if y<60 else ((0,-S) if y>S-60 else (0,))): cv2.line(img,(int((x+ox)*8),int((y+oy)*8)),(int((x+dx+ox)*8),int((y+dy+oy)*8)),c,w,cv2.LINE_AA,3)
def blades(base,pal,n,ln,seed,w=(1,2)):
    q=np.random.default_rng(seed); img=np.ascontiguousarray((np.clip(base,0,1)*255).astype(np.uint8)); P=[C(p)*255 for p in pal]; tone=u01(pn(1.8,2,24,seed+5))
    for i in range(n):
        x,y=q.uniform(0,S,2); a=q.normal(-1.57,.75); l=q.uniform(*ln); c=P[int(q.integers(len(P)))]*(.55+.65*(i/n))*(.72+.56*tone[int(y),int(x)])*q.uniform(.8,1.2); wline(img,x,y,np.cos(a)*l,np.sin(a)*l,tuple(np.clip(c,0,255).tolist()),int(q.integers(w[0],w[1]+1)))
    return img.astype(np.float32)/255
soil=mix(np.ones((S,S,3),np.float32)*C('4a4028'),C('2f2c18'),u01(pn(1.4,3,200,1)))
sv('grass',blades(soil,['6f8238','5d7430','83914a','4f6a2c','98a05c','a99f66'],42000,(9,26),2)*1.02)
j=blades(soil*.8,['3f5a28','4c6a30','2f4a22','5d7438','6b6a3c'],26000,(8,22),3); q=np.random.default_rng(4); im=np.ascontiguousarray((j*255).astype(np.uint8))
for i in range(900): x,y=q.uniform(20,S-20,2); c=C(['7a5a30','8f6a34','5a4426','6b7a3a'][int(q.integers(4))])*255*q.uniform(.6,1.1); cv2.ellipse(im,(int(x),int(y)),(int(q.uniform(5,12)),int(q.uniform(2,5))),q.uniform(0,180),0,360,tuple(c.tolist()),-1,cv2.LINE_AA)
sv('jungle',im.astype(np.float32)/255)
def pebbles(a,n,pal,rad,seed):
    q=np.random.default_rng(seed); im=np.ascontiguousarray((np.clip(a,0,1)*255).astype(np.uint8))
    for i in range(n):
        x,y=q.uniform(12,S-12,2); r=q.uniform(*rad); an=q.uniform(0,180); e=(int(x),int(y)); ax=(max(1,int(r)),max(1,int(r*q.uniform(.55,.9)))); c=C(pal[int(q.integers(len(pal)))])*255*q.uniform(.75,1.15); cv2.ellipse(im,(e[0]+1,e[1]+2),ax,an,0,360,tuple((c*.32).tolist()),-1,cv2.LINE_AA); cv2.ellipse(im,e,ax,an,0,360,tuple(c.tolist()),-1,cv2.LINE_AA); r>3 and cv2.ellipse(im,(e[0]-1,e[1]-1),(ax[0]//2,ax[1]//2),an,0,360,tuple(np.clip(c*1.18,0,255).tolist()),-1,cv2.LINE_AA)
    return im.astype(np.float32)/255
rip=np.sin((np.mgrid[0:S,0:S][0]/S*2*np.pi*14)+pn(2.2,2,20,6)*1.5)*.5+.35*pn(2,3,60,7)
sv('sand',pebbles((C('d8c49c')*(.90+.10*u01(pn(1.6,2,80,8))[...,None]))*light(rip*.045+pn(.2,90,512,9)*.020,1.)*(1+.045*pn(-.4,200,512,10)[...,None]),260,['efe4cc','b59a72','8f7a5c','f6efe0'],(1,3),11))
h=pn(1.9,3,300,12)*.10; sv('mud',pebbles((mix(np.ones((S,S,3),np.float32)*C('8a6c4c'),C('6a5038'),u01(pn(1.6,2,90,13))))*light(h+pn(.4,60,512,14)*.022,1.2),900,['9a8468','7a6650','b09a7c','5f5040'],(1.2,6),15))
r=np.abs(pn(1.9,2,200,16)); r2=np.abs(pn(1.7,5,400,17,.55,1.5)); h=-(np.clip(r,0,1.2)*.6+np.clip(r2,0,1)*.35); a=mix(np.ones((S,S,3),np.float32)*C('8f867a'),C('6d665e'),u01(pn(1.6,2,60,18))); a=mix(a,C('a39a86'),u01(pn(1.5,3,90,19))*.6); a=mix(a,C('5f6a3e'),np.clip(pn(1.7,3,60,20)-.9,0,1)*.75); sv('rock',a*light(h*1.1+pn(.7,60,512,21)*.035,1.15)*(1-.35*np.exp(-(r/.07)**2))[...,None])
sv('snow',(C('eef2f8')*(.95+.05*u01(pn(1.8,2,60,22))[...,None]))*light(pn(2.1,3,90,23)*.05+pn(.2,100,512,24)*.010,.7)+(np.random.default_rng(5).random((S,S,1))>.9975)*.08)
def cells(n,jit,seed,off=.5,rows=None):   # rounded stones: height 0 at joints, 1 on top
    q=np.random.default_rng(seed); rows=rows or n; pts=[]; ids=[]; k=0
    for i in range(rows):
        for m in range(n): pts.append(((m+off*(i%2)+.5+q.uniform(-jit,jit))*S/n%S,(i+.5+q.uniform(-jit,jit))*S/rows)); k+=1
    pts=np.array(pts); from scipy.spatial import cKDTree
    P=np.concatenate([pts+[a*S,b*S] for a in(-1,0,1) for b in(-1,0,1)]); I=np.tile(np.arange(k),9); yy,xx=np.mgrid[0:S,0:S]; w=pn(1.6,6,120,seed+3)*3; d,i=cKDTree(P).query(np.stack([xx+w,yy+np.roll(w,300,0)],-1).reshape(-1,2),k=2,workers=-1); e=(d[:,1]-d[:,0]).reshape(S,S)/(S/n); return np.clip(e*2.6,0,1),I[i[:,0]].reshape(S,S),k
def stones(name,H,I,k,pal,joint,seed,bump=.55,wear=1.,moss=0):
    q=np.random.default_rng(seed); col=np.array([C(pal[int(q.integers(len(pal)))])*q.uniform(.82,1.14) for _ in range(k)],np.float32)[I]; col*=(.80+.40*u01(pn(1.2,6,300,seed+1)))[...,None]; h=np.sqrt(np.clip(H,0,1))*bump+pn(1.3,12,400,seed+2)*.030*wear; a=mix(np.ones((S,S,3),np.float32)*C(joint)*(.8+.4*u01(pn(1,20,400,seed+4)))[...,None],col,np.clip(H*5-.25,0,1))
    if moss: a=mix(a,C('56683a')*(.8+.4*u01(pn(.8,30,400,seed+6)))[...,None],np.clip(pn(1.5,3,60,seed+5)*.8+.9-H*1.4-(1-moss),0,1)*.85)
    sv(name,a*light(h,1.25)*(1-.30*u01(pn(1.7,2,30,seed+7),2.6))[...,None]*1.12)
H,I,k=cells(13,.16,30); stones('cobble',H,I,k,['8d8a84','7a7873','9c978c','6c6c6e','a39a8a'],'3e3a32',31,.6,1,.35)
def rows(rw,cl,gap,seed,jx=.12,off=.5,rag=2.2):   # laid blocks with uneven edges
    q=np.random.default_rng(seed); H=np.zeros((S,S),np.float32); I=np.zeros((S,S),np.int32); yy,xx=np.mgrid[0:S,0:S].astype(np.float32); wx=pn(1.3,12,260,seed+1)*rag; wy=pn(1.3,12,260,seed+2)*rag; Y=(yy+wy)%S; k=0; hh=S/rw
    for r in range(rw):
        cut=(np.arange(cl)+off*(r%2)+q.uniform(-jx,jx,cl))*S/cl; m=(Y>=r*hh)&(Y<(r+1)*hh); X=(xx+wx-cut[0])%S; b=np.r_[cut-cut[0],S]; idx=np.clip(np.searchsorted(b,X[m],side='right')-1,0,cl-1); dl=X[m]-b[idx]; dr=b[idx+1]-X[m]; dy=np.minimum(Y[m]-r*hh,(r+1)*hh-Y[m]); H[m]=np.clip((np.minimum(np.minimum(dl,dr),dy)-gap)/7,0,1); I[m]=k+idx; k+=cl
    return H,I,k
def laid(name,rw,cl,gap,pal,joint,seed,**kw): H,I,k=rows(rw,cl,gap,seed,kw.pop('jx',.12),kw.pop('off',.5),kw.pop('rag',2.2)); stones(name,H,I,k,pal,joint,seed+50,**kw)
laid('pave',8,8,3,['b58a68','a87c5c','c29a78','9c7458','b99680'],'5f5038',40,bump=.35,moss=.3)
laid('palestone',8,4,2.5,['cfc2a4','c2b494','d8ccb0','b8a988'],'8a7a5c',41,bump=.4)
laid('sandstone',8,5,2.5,['cfa870','c29a62','d8b47e','b88f58'],'8a6a40',42,bump=.42)
laid('mudbrick',12,8,2.5,['a8804f','9a7446','b58d5c','8f6b40'],'6f5434',43,bump=.4,rag=3.2)
laid('brick',16,8,3.5,['8f4a36','9c5540','7d3f2f','a8644c','74443a'],'a59a86',44,bump=.32,jx=.02)
laid('greystone',9,6,2.5,['8f9092','7f8184','9c9c98','74777c'],'4a4a4c',45,bump=.42)
laid('darkstone',8,5,2.5,['4e525c','434751','5a5f69','3c4049'],'25272d',46,bump=.45)
laid('mossstone',8,5,3,['83806c','75745f','928d76','69694f'],'3c3c28',47,bump=.5,moss=.75)
a=np.ones((S,S,3),np.float32)*C('e6e0d4'); st=u01(pn(1.9,2,40,50,1.6,.5)); a=mix(a,C('bdb29c'),np.clip(st-.55,0,1)*1.1); a*=(.95+.06*u01(pn(.9,20,400,51)))[...,None]; q=np.random.default_rng(6); cr=np.zeros((S,S),np.uint8)
for i in range(7):
    p=q.uniform(60,S-60,2); d=q.uniform(0,6.28)
    for k_ in range(24): d+=q.normal(0,.5); n_=p+np.array([np.cos(d),np.sin(d)])*q.uniform(5,14); cv2.line(cr,tuple(int(z) for z in p%S),tuple(int(z) for z in n_%S),255,1,cv2.LINE_AA) if np.abs(p%S-n_%S).max()<60 else None; p=n_
sv('plaster',a*light(pn(.5,40,512,52)*.030+pn(1.8,3,40,53)*.03,1.)*(1-.28*(cr/255.))[...,None])
def wood(name,base,rw,seed,cl=2,gap=2,worn=.35,paint=None):
    q=np.random.default_rng(seed); H,I,k=rows(rw,cl,gap,seed,.25,.37,.5); yy,xx=np.mgrid[0:S,0:S]; b=np.zeros((S,S),np.float32); sh=q.integers(0,S,k)[I]; g=pn(1.5,2,400,seed+1,1.,.09); g2=pn(.8,30,512,seed+2,1.,.04); 
    Y=(yy+sh)%S; X=(xx+sh*3)%S; gr=g[Y,X]; g2=g2[Y,X]; col=C(base)*q.uniform(.78,1.14,k)[I][...,None]*(.86+.16*u01(gr)+.16*u01(g2)-.02)[...,None]*1.08
    for i in range(16):
        x,y=q.uniform(20,S-20,2); r_=q.uniform(5,11); d=np.hypot((xx-x)/1.9,yy-y); col=mix(col,C(base)*.42,np.exp(-(d/r_)**2)*.8*(H>.5)); col*=(1-.12*np.exp(-((d-r_*2)/3)**2))[...,None]
    if paint: wr=np.clip(pn(1.4,4,200,seed+4,1.,.3)-1.2+worn,0,1); col=mix(C(paint)*(.84+.18*u01(gr))[...,None]*q.uniform(.92,1.06,k)[I][...,None],col,wr)
    sv(name,col*light(np.minimum(H,1)*.30+g2*.016+gr*.012,1.1)*np.clip(H*3+.28,0,1)[...,None])
wood('planks','a07a52',8,60); wood('floor','8a5f3c',10,61); wood('redwood','8a4a34',10,62,cl=1,paint='9c3a2c'); wood('darkwood','5a4030',8,63); wood('greywood','8f8474',9,64,cl=1); wood('greenwood','8a7458',9,65,cl=1,paint='4b7a60'); wood('bluewood','8a7458',9,66,cl=1,paint='3f6c98'); wood('whitewood','a8957a',9,67,cl=1,paint='e4dfd2')
yy,xx=np.mgrid[0:S,0:S]; g=np.sin(xx/S*2*np.pi*128)*.5+pn(.8,40,512,80,1.,.05)*.5; a=C('b8ad78')*(.92+.07*g+.05*pn(1.5,3,60,81))[...,None]; e=np.minimum(yy%512,512-yy%512); a=mix(a,C('2f3a34'),(e<16).astype(np.float32)); sv('tatami',a*light(g*.02,1.))
def tiles(name,pal,rw,cl,seed,joint='2c1c16',curve=.55):
    q=np.random.default_rng(seed); yy,xx=np.mgrid[0:S,0:S].astype(np.float32); hh=S/rw; ww=S/cl; wob=pn(1.5,8,200,seed+1)*1.6; r=((yy+wob)//hh).astype(int)%rw; fy=((yy+wob)%hh)/hh; x=(xx+wob+(r%2)*ww/2)%S; c_=(x//ww).astype(int); fx_=(x%ww)/ww; k=rw*cl; col=np.array([C(pal[int(q.integers(len(pal)))])*q.uniform(.74,1.16) for _ in range(k)],np.float32)[r*cl+c_]
    prof=np.sin(np.pi*fx_)**.6*curve; h=prof+fy*.35; a=col*(.80+.36*u01(pn(1.1,8,400,seed+2)))[...,None]; a=mix(a,C('5c5a3e'),np.clip(pn(1.6,3,60,seed+3)-1.0,0,1)*.7); a*=np.clip(fy*7+.25,0,1)[...,None]*(1-.55*np.exp(-(np.minimum(fx_,1-fx_)/.035)**2))[...,None]; sv(name,a*light(h*.9+pn(1.,20,400,seed+4)*.03,1.1))
tiles('rooftile',['a5583a','b5663f','8f4a33','bf7a50','9c6246'],10,12,70); tiles('slate',['5a6270','4c5460','68707c','525a66'],10,8,71,curve=.10); tiles('greentile',['3f6f5c','4c7f68','35604f','5a8a70'],10,12,72)
q=np.random.default_rng(8); im=np.ascontiguousarray((np.ones((S,S,3),np.float32)*C('4e3c22')*255).astype(np.uint8))
for i in range(26000): x,y=q.uniform(0,S,2); l=q.uniform(26,70); a_=1.57+q.normal(0,.10); lay=(y%128)/128; c=C(['a58a5a','8f7446','bda070','7a6238','9a8a6a'][int(q.integers(5))])*255*(.55+.55*lay)*q.uniform(.75,1.15); wline(im,x,y,np.cos(a_)*l*.6,np.sin(a_)*l*.6,tuple(c.tolist()),int(q.integers(1,3)))
sv('thatch',im.astype(np.float32)/255)
r=np.abs(pn(1.4,4,300,73,.55,2.6)); h=np.clip(r,0,1.1); a=mix(np.ones((S,S,3),np.float32)*C('4a3a2c'),C('8a745a'),np.clip(h*.9,0,1)); a=mix(a,C('6a7448'),np.clip(pn(1.6,3,40,74)-1.1,0,1)*.6); sv('bark',a*light(h*.34+pn(.8,40,500,75)*.03,1.2))
# foliage: olive and shaded instead of bright
def grade(n,sat,val,hue=None,k=0.,noise=.16):
    a=cv2.imread(OLD+n+'.png',-1); h=cv2.cvtColor(a[...,:3].astype(np.float32)/255,cv2.COLOR_BGR2HSV); g=(h[...,0]>60)&(h[...,0]<190)
    if hue is not None: h[...,0]=np.where(g,h[...,0]*(1-k)+hue*k,h[...,0])
    h[...,1]*=np.where(g,sat,min(1,sat+.12)); h[...,2]*=np.where(g,val,min(1.,val+.1)); b=cv2.cvtColor(h,cv2.COLOR_HSV2BGR); m=cv2.resize(pn(1.3,6,200,len(n)),(a.shape[1],a.shape[0]))*noise; cx=np.linspace(-1,1,a.shape[1])[None]; cy=np.linspace(-1,1,a.shape[0])[:,None]; b=b*(1+m)[...,None]*(1.08-.30*np.clip(cy,-1,1))[...,None]; b[a[...,3]<20]=b[a[...,3]>200].mean(0); cv2.imwrite(W+n+'.png',np.dstack([np.clip(b,0,1)*255,a[...,3:]]).astype(np.uint8))
for n,s_,v_,h_,k_ in(('leaf',.72,.74,82,.45),('leaf_dark',.62,.72,100,.45),('leaf_mix',.70,.78,85,.4),('leaf_vine',.70,.78,85,.4),('frond',.66,.74,84,.45),('pine',.55,.70,118,.35),('pinesnow',.55,.86,118,.35),('sakura',.62,.95,None,0),('autumn',.78,.80,None,0),('cypress',.60,.78,105,.3),('dryleaf',.62,.86,None,0),('tuft',.60,.74,76,.6),('reed',.62,.82,None,0),('heliconia',.66,.76,92,.4),('wisteria',.6,.92,None,0)): grade(n,s_,v_,h_,k_)
# soft real clouds
for i in range(3):
    Hc,Wc=620,1400; yy,xx=np.mgrid[0:Hc,0:Wc].astype(np.float32); q=np.random.default_rng(90+i); base=np.zeros((Hc,Wc),np.float32)
    for k_ in range(26): cx=Wc/2+q.normal(0,Wc*.19); up=q.uniform(0,1)**1.4*(1-abs(cx-Wc/2)/(Wc*.62)); cy=Hc*.80-up*Hc*.50; r_=q.uniform(60,140)*(1.15-.4*up); base=np.maximum(base,np.clip(1.25-np.hypot((xx-cx)/1.35,yy-cy)/r_,0,1.2))
    big=lambda *a_:np.tile(pn(*a_),(1,2))[:Hc,:Wc]; f=base+big(2.2,3,120,91+i)*.13-np.abs(big(2.1,5,160,95+i))*.07+.03; f=cv2.GaussianBlur(f,(0,0),2.5); al=np.clip((f-.28)/.42,0,1)**1.3*np.clip((Hc*.90-yy)/90,0,1)*np.clip(yy/60,0,1)*np.clip(xx/90,0,1)*np.clip((Wc-xx)/90,0,1); hh=cv2.GaussianBlur(f,(0,0),13); hl=cv2.GaussianBlur(f,(0,0),40); li=cv2.GaussianBlur(np.clip(.80+(np.roll(hh,-12,0)-np.roll(hh,12,0))*.75+(hh-hl)*.35-(yy/Hc-.5)*.40,.5,1.),(0,0),3); cv2.imwrite(W+'cloud%d.png'%i,(np.dstack([li,li,li,al])*255).astype(np.uint8))
print('done')
