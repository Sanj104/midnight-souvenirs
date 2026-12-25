import sys; sys.path.insert(0,'/home/claude/art'); from lib import *
import re
src=open('/home/claude/MidnightSouvenirs/scripts/intro.gd').read(); b=src[src.index('const LANDS := [')+15:]; b=b[:b.index(']]')+2]; LANDS=eval(b.replace('\n',' '))
K=2; W,H=1280*K,720*K; C=lambda h:np.array([int(h[i:i+2],16) for i in(0,2,4)],np.float32)/255; R=np.random.default_rng(4)
n1=fbm(H,W,6,6,.55,3); n2=fbm(H,W,24,5,.55,4); n3=fbm(H,W,90,3,.6,5); X,Y=np.meshgrid(np.arange(W)/K,np.arange(H)/K)
m=np.zeros((H,W),np.uint8)
for l in LANDS:
    p=np.array(l,float).reshape(-1,2); cv2.fillPoly(m,[np.round(curve(p,12)*K).astype(np.int32)],255,cv2.LINE_AA)
wob=np.stack([(X*K+(n2-.5)*52+(n1-.5)*30),(Y*K+(fbm(H,W,24,5,.55,9)-.5)*52)],-1).astype(np.float32); m=cv2.remap(m,wob[...,0],wob[...,1],cv2.INTER_LINEAR); land=m>127
di=cv2.distanceTransform((land*255).astype(np.uint8),cv2.DIST_L2,5)/K; do=cv2.distanceTransform(((~land)*255).astype(np.uint8),cv2.DIST_L2,5)/K
s=lambda a,b,x:np.clip((x-a)/(b-a),0,1)[...,None]; mx=lambda a,b,k:a*(1-k)+b*k
sea=mx(C('5fd6d8'),C('2f9fc8'),s(2,26,do+n2*10)); sea=mx(sea,C('1c6ea8'),s(20,95,do+n1*40)); sea=mx(sea,C('17508c'),s(90,200,do+n1*60)); sea*=(.93+.14*n2[...,None]); 
for a in (7,14,22): sea=mx(sea,np.ones(3),(.42*np.exp(-((do-a-3*np.sin(X/14)+n3*3)/.9)**2)*(1-a/34))[...,None])
lat=Y; t=n1*60+n2*30-45
g=mx(C('9ccf5a'),C('6fae48'),s(.35,.7,n2)); g=mx(g,C('4f9440'),(s(330,420,lat+t)*(1-s(600,660,lat+t)))*s(.35,.6,n1)); des=np.exp(-(((X-735)/105)**2+((Y-350-t*.4)/46)**2))+np.exp(-(((X-850)/72)**2+((Y-282-t*.3)/40)**2))+.9*np.exp(-(((X-1115)/60)**2+((Y-545)/36)**2)); g=mx(g,C('f0c878'),np.clip(des*1.7-.35,0,1)[...,None]); g=mx(g,C('f4f8fc'),1-s(95,165,lat+t)); aut=np.exp(-(((X-520)/40)**2+((Y-170)/50)**2)); g=mx(g,C('d8b050'),(aut*.5)[...,None])
gx=cv2.Sobel(cv2.GaussianBlur(n1*3+n2*1.4,(0,0),3).astype(np.float32),cv2.CV_32F,1,0); gy=cv2.Sobel(cv2.GaussianBlur(n1*3+n2*1.4,(0,0),3).astype(np.float32),cv2.CV_32F,0,1); g*=np.clip(1-(gx+gy)*5.,.72,1.25)[...,None]; g=mx(C('f7e2a8'),g,s(3,9,di+n3*4)); im=np.where(land[...,None],g,sea).astype(np.float32)
sh=cv2.GaussianBlur(land.astype(np.float32),(0,0),7); M=np.float32([[1,0,7],[0,1,10]]); sh=cv2.warpAffine(sh,M,(W,H)); im=np.where(land[...,None],im,im*(1-.38*sh[...,None])); ed=np.exp(-((np.where(land,di,do))/.8)**2)[...,None]; im=mx(im,C('8a5a30'),ed*.55)
def tri(p,c): cv2.fillPoly(im,[np.round(np.array(p)*16).astype(np.int32)],tuple(float(v) for v in np.clip(c,0,1)),cv2.LINE_AA,4)
def ok(x,y,d): i,j=int(y*K),int(x*K); return 0<=i<H and 0<=j<W and di[i,j]>d
P=[(905,500),(690,122),(430,500),(712,348),(845,262),(655,232),(265,345),(1150,250),(530,172),(985,345)]; far=lambda x,y,r:all((x-a)**2+(y-b)**2>r*r for a,b in P)
st=[]
for _ in range(5200):
    x,y=R.uniform(80,1210),R.uniform(40,670)
    if not ok(x,y,9): continue
    q=[z for z in st if (x-z[0])**2+(y-z[1])**2<(11 if z[2]=='t' else 21)**2]
    if q or not far(x,y,30): continue
    i,j=int(y*K),int(x*K); st.append((x,y,'m' if n1[i,j]>.60 and di[i,j]>14 else 't'))
for x,y,k in sorted(st,key=lambda z:z[1]):
    i,j=int(y*K),int(x*K); D=des[i,j]; x*=K;y*=K
    if k=='m':
        z=R.uniform(15,24)*K*.62; c=C('a58c78') if D<.4 else C('d9a45a'); tri([(x-z,y+z*.5),(x,y-z*.8),(x+z,y+z*.5)],c*.78); tri([(x-z,y+z*.5),(x,y-z*.8),(x+z*.12,y-z*.1),(x-z*.12,y+z*.5)],c*1.12)
        if y/K<330: tri([(x-z*.34,y-z*.32),(x,y-z*.8),(x+z*.34,y-z*.32),(x+z*.1,y-z*.42),(x-z*.08,y-z*.24)],np.ones(3)*.98)
    elif D>.45: tri([(x-9,y+3),(x-2,y-4),(x+8,y+3)],C('e0ae5a'))
    elif y/K<230:
        for a,w in ((0,6.4),(5,5)): tri([(x-w,y+4-a),(x,y-9-a),(x+w,y+4-a)],C('3f7f5a')*(1+a*.03)); 
    else:
        cv2.circle(im,(int(x+1),int(y+2)),7,tuple(map(float,C('2f6a34'))),-1,cv2.LINE_AA); cv2.circle(im,(int(x),int(y)),6,tuple(map(float,C('5fa844')*R.uniform(.85,1.15))),-1,cv2.LINE_AA); cv2.circle(im,(int(x-2),int(y-2)),2,tuple(map(float,C('b4e070'))),-1,cv2.LINE_AA)
# compass rose
cx,cy=150*K,560*K
for k in range(16):
    a=k*np.pi/8; r=(62 if k%4==0 else (42 if k%2==0 else 26))*K*.62; u=np.array([np.sin(a),-np.cos(a)]); v=np.array([-u[1],u[0]]); o=np.array([cx,cy]); tri([o,o+u*r*.24+v*r*.13,o+u*r],C('fff2d0')); tri([o,o+u*r*.24-v*r*.13,o+u*r],C('e0604a') if k==0 else C('d9a040'))
cv2.circle(im,(cx,cy),int(48*K*.62),tuple(map(float,C('fff2d0'))),3,cv2.LINE_AA); im*=(.97+.05*n3[...,None])
v=1-.28*np.clip(np.hypot((X-640)/760,(Y-360)/460)-.55,0,1)[...,None]; im=np.clip(im*v,0,1); O='/home/claude/MidnightSouvenirs/art2d/'
cv2.imwrite(O+'worldmap.jpg',(im[...,::-1]*255).astype(np.uint8),[1,90]); a=mx(im,im.mean(2,keepdims=True)*C('ffe9c0')*1.25,.45); a=a*.8+C('f2dcae')*.2; cv2.imwrite('/home/claude/gen/page.jpg',(np.clip(a,0,1)[...,::-1]*255).astype(np.uint8),[1,92]); print('map')
