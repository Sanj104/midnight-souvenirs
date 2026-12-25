# The villains, built like the people but with horns, armour, crowns, capes and glowing eyes.
import re
from people import *
cap=lambda a,b,r0,r1,c,zs=1.:('c',a,b,r0,r1,c,zs); ell=lambda p,r,c:('e',p,r,c); box=lambda p,s,rd,c:('b',p,s,c)
dk=lambda c,f:''.join('%02x'%int(np.clip(int(c[i:i+2],16)*f,0,255)) for i in (0,2,4))
src=open('/home/claude/w3d/mons.py').read(); src=src[src.index('M={}'):src.index('# ---- animals')]; exec(src)
GL=dict(re.findall(r'"(\w+)": \["([0-9a-f]{6})"',open('/home/claude/MidnightSouvenirs/scripts/hero3d.gd').read()))
BOSS=['giant','rootking','pharaoh','sorcerer','sandgiant','conductor','phantom','keeper']
CAPE=dict(pharaoh='b8862a',sorcerer='4a1f78',conductor='22306a',samurai='8a2434',shadowk='3a2470',keeper='2a1a5a',inkknight='3a1438',sandman='8a5a2c',ironsent='7a3a2a',tombguard='2f5a8f',drownbig='2f5a54',draugr='5a7a9a',giant='4a8ab8',livestatue='b8a878')
MASK={'mummy','ironsent','inkknight','stonewar','serpgolem','phantom','shadowk','keeper'}
V={}
for i,(n,m) in enumerate(M.items()):
    t=m['top']; c1,c2=m['c1'],m['c2']; w=m.get('wide',1.); p=dict(g='male',age=ad,race=Ca,skin=m['skin'],hair=m.get('hair','2a2430'),style={'messy':'messy','long':'long','curly':'curly','none':'bald'}[m['hs_']],eye=GL[n],glow=GL[n],evil=1 if n not in MASK else 2,seed=60+i,mu='maxmuscle' if w>1.2 else 'averagemuscle',we=min(.55,max(0,(w-1.25)*1.0)),bulk=1+.34*(w-1),prims=m['more'],top=c1,sleeve=.55,shoec=m['sc'],bot=m.get('lc',c1),leg={'shorts':.95,'rolled':1.3,'trousers':1.75,'skirt':.6}.get(m.get('low'),1.75),shoe='boot' if m['shoe']=='boot' else 'sandal',boss=n in BOSS)
    if t=='vest': p.update(top=m['shirt'],sleeve=1.8,vest=c1)
    if t in('coat','jacket'): p.update(top=m['shirt'],sleeve=1.85,jacket=c1,buttons=c2,cuff=c2,belt=c2)
    if t=='coat': p.update(skirt=dict(y=0,len='mid' if n in BOSS else 'knee',flare=.55,c=c1,hem=c2,pl=.8))
    if t=='robe': p.update(sleeve=1.85,cuff=c2,belt=c2,skirt=dict(y=0,len='long',flare=.45,c=c1,hem=c2))
    if m.get('low')=='skirt': p.update(skirt=dict(y=0,len='knee',flare=.4,c=m['lc'],hem=c2))
    if t=='tee' and c1==m['skin']: p['sleeve']=0.02
    if n in('sandgiant','serpgolem','rootking','stonewar','brass','mummy','livestatue','woodling','barkbrute','giant'): p['sleeve']=1.85
    if m.get('beard'): p.update(beard=1.,beardlen=.06 if n not in('livestatue',) else .035,beardc=m['beard'])
    if m.get('hat') in('turban','cap'): p['hat']=(m['hat'],m['hc'],c2)
    if n in('pharaoh','tombguard'): p['nemes']=('2a5fae','f2c23f'); p['prims']=dict(p['prims']); p['prims']['face']=[q for q in p['prims']['face'] if not(q[0]=='e' and q[2][1]<2) and not(q[0]=='c' and q[1][0]==-6)]
    if n in CAPE: p['cape']=CAPE[n]
    V[n]=p
if __name__=='__main__':
    names=sys.argv[1].split(',') if len(sys.argv)>1 else list(V)
    for n in names: build(n,V[n],False)
