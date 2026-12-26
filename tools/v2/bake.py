"""Small pictures the shaders read instead of working noise out for every pixel, plus heights in a form that loads at once."""
import numpy as np,cv2,json,glob,os
S=256; rng=np.random.default_rng(7)
def value(f,seed):          # tileable smooth noise with f cells across
    g=np.random.default_rng(seed).random((f,f)); t=np.arange(S)*f/S; i=t.astype(int); u=t-i; u=u*u*u*(u*(u*6-15)+10); a,b=i%f,(i+1)%f
    r=lambda y:g[y][:,a]*(1-u)+g[y][:,b]*u; return r(a)*(1-u[:,None])+r(b)*u[:,None]
def fbm(f,o,s):
    z=sum(value(f*2**k,s+k)*.5**k for k in range(o)); z-=z.min(); return z/z.max()
flat=lambda z:(np.argsort(np.argsort(z.ravel())).reshape(z.shape)/z.size)*.35+z*.65
r=fbm(4,6,10); g=fbm(8,5,40); b=1-abs(2*fbm(6,3,70)-1); b=((b-b.min())/np.ptp(b))**2.2
a=rng.random((S,S)); 
for _ in range(24):         # push towards blue noise so that the dither pattern is fine and even
    h=a-cv2.GaussianBlur(np.pad(a,8,mode='wrap'),(0,0),1.6)[8:-8,8:-8]; a=(np.argsort(np.argsort(h.ravel())).reshape(S,S)+.5)/S/S
im=np.stack([b,flat(g),flat(r),a],-1); cv2.imwrite('game/world/noise.png',np.round(im*255).astype(np.uint8))   # opencv order: B G R A
SRC=os.environ.get('KIT_SRC','../old_game/world/')
for p in sorted(glob.glob(SRC+'*/height.bin')):
    d=os.path.basename(os.path.dirname(p)); n=int(json.load(open(SRC+d+'/place.json'))['n']); h=np.fromfile(p,'<u2').astype(np.float32)*.005-40; H=h.reshape(n,n); h.astype('<f2').tofile('game/world/%s/height.bin'%d)
    c=50; k=(n-1)//c; hi=[[float(H[j*c:j*c+c+1,i*c:i*c+c+1].max()) for i in range(k)] for j in range(k)]; lo=[[float(H[j*c:j*c+c+1,i*c:i*c+c+1].min()) for i in range(k)] for j in range(k)]
    json.dump({'lo':np.round(np.ravel(lo),2).tolist(),'hi':np.round(np.ravel(hi),2).tolist()},open('game/world/%s/chunks.json'%d,'w'),separators=(',',':')); print(d,n,k,'worst error %.3f m'%abs(h.astype('<f2')-h).max())
