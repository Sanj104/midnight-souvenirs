src=open('/home/claude/w3d/tex.py').read(); a=src.index("# plaster:"); exec(src[:a]); p=src.index('def planks('); p2=src.index("planks('planks'"); exec(src[p:p2]); i=src.index("def leafset("); j=src.index("GR=["); exec(src[i:j])
def bricks(n,rows,cols,mort,pal,gap=5,var=.06,rough=.18,seed=1,edge=True):
    q=np.random.default_rng(seed); a=np.ones((S,S,3),np.float32)*C(mort); h=S//rows; w=S//cols
    for r in range(rows):
        for c in range(-1,cols+1):
            x=c*w+(r%2)*w//2; y=r*h; k=C(pal[int(q.integers(len(pal)))])*q.uniform(1-var,1+var); poly(a,[(x+gap,y+gap),(x+w-gap,y+gap+q.uniform(-1,1)),(x+w-gap,y+h-gap),(x+gap,y+h-gap)],k)
            if edge: line(a,(x+gap+2,y+gap+2),(x+w-gap-2,y+gap+2),3,np.clip(k*1.16,0,1)); line(a,(x+gap+2,y+h-gap-2),(x+w-gap-2,y+h-gap-2),3,k*.8)
    a*=(1-rough/2+rough*nz(14,5,seed+60)[...,None]); sv(n,a)
# snow and ice
n=nz(4,5,71)[...,None]; sv('snow',C('f4f8ff')*(.93+.09*n)+.05*(R.random((S,S,1))>.993)); 
n=nz(4,6,72)[...,None]; a=C('a9dcf2')*(.78+.4*n)
for i in range(26):
    p=R.uniform(0,S,2); d=R.uniform(0,6.28)
    for k in range(9): d+=R.normal(0,.45); q=p+np.array([np.cos(d),np.sin(d)])*R.uniform(20,60); line(a,p,q,int(R.integers(1,4)),C('f2fcff')); p=q
sv('ice',a)
planks('redwood','b5402f',10,'5a1a14',73,4); planks('darkwood','6a4a38',8,'2c1c14',74,5); planks('greywood','a99c8c',9,'5d5248',75,5); planks('greenwood','4f8f6a',9,'2b5a40',76,4)
bricks('sandstone',8,5,'b98f58',['e6c68c','ddb979','ecd09a','d6b070'],4,.05,.2,3); bricks('mudbrick',12,8,'9a6a3e',['c99a62','bd8b54','d4a86e'],3,.07,.24,4); bricks('brick',16,8,'c9b9a4',['a8533c','b8614a','9a4632','c0705a'],4,.08,.18,5); bricks('greystone',9,6,'6f7278',['a9abae','9a9da3','b6b7b5','8f939b'],5,.08,.26,6); bricks('palestone',8,4,'bfa886',['ead9b8','e2cfa9','f0e2c6'],3,.04,.14,7); bricks('mossstone',8,5,'3f4a34',['8f9a80','7f8c72','a3aa8c','76876a'],5,.1,.35,8); bricks('cobble',14,14,'5a5650',['9b958b','a9a398','8a857c','b4aea3'],7,.1,.25,9,False); bricks('darkstone',8,5,'262a36',['4d5468','454b5e','586076'],5,.1,.3,10); bricks('goldtile',10,10,'a8782a',['f0c25a','e6b348','f7d27a'],4,.06,.1,11)
# blue glazed tiles with stars, like the arches of the lantern market
a=np.ones((S,S,3),np.float32)*C('1f5f9f'); q=S//8
for r in range(8):
    for c in range(8):
        x,y=c*q+q/2,r*q+q/2; k=C(['2a7fc0','2f8fc4','246fae'][(r*3+c)%3]); poly(a,[(x-q/2+2,y-q/2+2),(x+q/2-2,y-q/2+2),(x+q/2-2,y+q/2-2),(x-q/2+2,y+q/2-2)],k)
        st=[(x+np.cos(t*np.pi/8)*q*(.44 if t%2==0 else .27),y+np.sin(t*np.pi/8)*q*(.44 if t%2==0 else .27)) for t in range(16)]; poly(a,st,C('f3e2a8')); poly(a,[(x+(px-x)*.72,y+(py-y)*.72) for px,py in st],C('3fb0b8')); cv2.circle(a,(int(x),int(y)),int(q*.12),(1,.95,.8),-1,cv2.LINE_AA)
sv('bluetile',a*(.92+.16*nz(9,4,77)[...,None]))
n=nz(3,6,78); v=np.abs(np.sin(nz(3,5,79)*16+n*7)); sv('marble',C('f6f2ec')*(.93+.08*n[...,None])*(1-.28*np.clip(1-v*7,0,1)[...,None]))
a=np.ones((S,S,3),np.float32); 
for r in range(8):
    for c in range(8): poly(a,[(c*128,r*128),(c*128+128,r*128),(c*128+128,r*128+128),(c*128,r*128+128)],C('f2ece2') if (r+c)%2 else C('8a4a3c'))
sv('checker',a*(.93+.12*nz(6,5,80)[...,None]))
# painted Egyptian wall: rows of invented simple signs, birds, eyes, reeds, suns
a=np.ones((S,S,3),np.float32)*C('e8cd96')*(.9+.16*nz(8,5,81)[...,None]); q=np.random.default_rng(5); K=['2f7f9f','b5462f','2f6a4a','c98a2f','3a2c28']
for r in range(4):
    y=r*256; cv2.rectangle(a,(0,y),(S,y+20),tuple(float(v) for v in C('b5462f')),-1); cv2.rectangle(a,(0,y+24),(S,y+36),tuple(float(v) for v in C('2f7f9f')),-1)
    for c in range(8):
        x=c*128+64; cy=y+146; k=C(K[int(q.integers(5))]); t=int(q.integers(7))
        if t==0: cv2.circle(a,(x,cy-30),34,tuple(map(float,C('d9632f'))),-1,cv2.LINE_AA); poly(a,[(x-50,cy+20),(x+50,cy+20),(x+40,cy+34),(x-40,cy+34)],k)
        elif t==1: poly(a,curve([(x-50,cy),(x,cy-32),(x+50,cy),(x,cy+26)],6),(1,1,.95)); cv2.circle(a,(x,cy-2),17,tuple(map(float,k)),-1,cv2.LINE_AA); line(a,(x-54,cy-30),(x+54,cy-34),7,k); line(a,(x+10,cy+24),(x+36,cy+62),7,k)
        elif t==2:
            for z in range(3): line(a,(x-36+z*36,cy+60),(x-30+z*36,cy-46),8,k); cv2.ellipse(a,(x-28+z*36,cy-56),(10,24),0,0,360,tuple(map(float,C('d9632f'))),-1,cv2.LINE_AA)
        elif t==3: poly(a,curve([(x-50,cy+30),(x-20,cy-14),(x+6,cy-50),(x+34,cy-56),(x+30,cy-20),(x+20,cy+30),(x-20,cy+40)],6),k); line(a,(x,cy+36),(x,cy+70),6,k); line(a,(x+34,cy-52),(x+52,cy-46),6,C('d98a2f'))
        elif t==4:
            for z in range(3): poly(a,[(x-50+(i*20),cy-34+z*34+(10 if i%2 else -8)) for i in range(6)]+[(x+50-(i*20),cy-22+z*34+(10 if (5-i)%2 else -8)) for i in range(6)],k)
        elif t==5: poly(a,[(x-44,cy+60),(x+44,cy+60),(x,cy-50)],k); poly(a,[(x-20,cy+50),(x+20,cy+50),(x,cy-6)],C('f0d9a0'))
        else: cv2.rectangle(a,(x-36,cy-46),(x+36,cy+60),tuple(map(float,k)),9); cv2.rectangle(a,(x-12,cy-16),(x+12,cy+60),tuple(map(float,C('d98a2f'))),-1)
sv('glyph',a)
# stepped carving for the jungle temples (our own spirals and steps)
g=np.ones((S,S),np.float32)*.6
for r in range(4):
    for c in range(4):
        x,y=c*256+128,r*256+128
        if (r+c)%2: 
            for k in range(4): cv2.rectangle(g,(x-104+k*24,y-104+k*24),(x+104-k*24,y+104-k*24),float(.35 if k%2 else .85),10)
        else:
            p=[(x+np.cos(t)*t*9,y+np.sin(t)*t*9) for t in np.linspace(0,11.5,60)]; cv2.polylines(g,[np.int32(p)],False,.32,14,cv2.LINE_AA); cv2.polylines(g,[np.int32(p)-3],False,.9,5,cv2.LINE_AA)
    cv2.rectangle(g,(0,r*256-6),(S,r*256+8),.3,-1)
ms=np.clip((nz(6,5,82)-.5)*5,0,1)[...,None]; sv('carving',(C('b8b096')*(.35+.8*g[...,None])*(.8+.4*nz(10,5,83)[...,None]))*(1-.35*ms)+C('5f8a4a')*.35*ms*(.4+g[...,None]))
a=np.ones((S,S,3),np.float32)*C('faf3e0')*(.96+.06*nz(20,4,84)[...,None])
for k in range(0,S,128): cv2.rectangle(a,(k-7,0),(k+7,S),tuple(map(float,C('6a4630'))),-1)
for k in range(0,S,170): cv2.rectangle(a,(0,k-6),(S,k+6),tuple(map(float,C('6a4630'))),-1)
sv('shoji',a)
a=np.zeros((S,S,3),np.float32)
for r in range(16):
    for c in range(9): x=c*128+(r%2)*64-64; y=r*64; poly(a,[(x+3,y),(x+125,y),(x+125,y+40),(x+64,y+66),(x+3,y+40)],C(['4a5a72','55657e','414f66'][int(R.integers(3))])); line(a,(x+8,y+4),(x+120,y+4),4,C('8292aa'))
sv('slate',a*(.9+.2*nz(20,4,85)[...,None])); im=cv2.imread(O+'slate.jpg').astype(np.float32); sv('greentile',np.clip(im[...,::-1]/255*C('9ad0b0')*1.5,0,1))
# carpets, bark, mud, circuit of gears
for nme,p in (('carpetR',['8f2436','e2b04a','2f4a7e','f3dfb0']),('carpetB',['24508f','e8c25a','b5323f','f0e2c0'])):
    a=np.ones((S,S,3),np.float32)*C(p[0])
    for r in range(4):
        for c in range(4):
            x,y=c*256+128,r*256+128
            for k,sz in enumerate((120,96,66,34)): poly(a,[(x,y-sz),(x+sz,y),(x,y+sz),(x-sz,y)],C(p[(k+1)%4]))
            for dx,dy in ((-128,-128),(128,-128),(-128,128),(128,128)): cv2.circle(a,(x+dx,y+dy),26,tuple(map(float,C(p[1]))),-1,cv2.LINE_AA); cv2.circle(a,(x+dx,y+dy),14,tuple(map(float,C(p[2]))),-1,cv2.LINE_AA)
    sv(nme,a*(.88+.22*nz(60,3,86)[...,None]))
g=tile(fbm(S+160,S+160,26,6,.6,87,6.)); sv('bark',C('7a5a40')*(.35+1.1*g[...,None])*(1-.0*g[...,None])); sv('mud',C('9a7048')*(.72+.5*nz(8,6,88)[...,None])); sv('jungle',C('5a7a3a')*(.55+.8*nz(12,6,89)[...,None]))
# windows that glow at night
def lit(n,c1,c2,kind):
    a=np.ones((512,384,3),np.float32)*C(c1); yy=np.linspace(0,1,512)[:,None,None]; a=a*(1-.35*yy)+C(c2)*.35*yy; fr=tuple(map(float,C('3a2a24')))
    if kind=='grid':
        for x in range(0,385,96): cv2.rectangle(a,(x-6,0),(x+6,512),fr,-1)
        for y in range(0,513,102): cv2.rectangle(a,(0,y-6),(384,y+6),fr,-1)
    if kind=='diamond':
        for k in range(-6,12): line(a,(k*64,0),(k*64+512,512),5,fr); line(a,(k*64+512-200,0),(k*64-200,512),5,fr)
        cv2.rectangle(a,(0,0),(383,511),fr,16)
    if kind=='star':
        for x in range(48,384,96):
            for y in range(48,512,96): cv2.circle(a,(x,y),30,fr,9,cv2.LINE_AA); line(a,(x-48,y-48),(x+48,y+48),6,fr); line(a,(x+48,y-48),(x-48,y+48),6,fr)
    if kind=='four': cv2.rectangle(a,(0,0),(383,511),(.95,.94,.9),26); cv2.rectangle(a,(180,0),(204,512),(.95,.94,.9),-1); cv2.rectangle(a,(0,246),(384,266),(.95,.94,.9),-1)
    sv(n,a)
lit('w_grid','ffe7b0','f2b866','grid'); lit('w_diamond','ffd98a','e89a4a','diamond'); lit('w_star','ffcf80','e07a4a','star'); lit('w_four','ffe4a8','f0b060','four')
# clock face, travel portrait paintings, scarab door
a=np.zeros((768,768,3),np.float32); a[:]=C('1c2a3a'); cv2.circle(a,(384,384),372,tuple(map(float,C('d9b45a'))),-1,cv2.LINE_AA); cv2.circle(a,(384,384),340,tuple(map(float,C('fbf4dc'))),-1,cv2.LINE_AA)
for k in range(60): t=k*np.pi/30; r=300 if k%5 else 276; line(a,(384+np.cos(t)*r,384+np.sin(t)*r),(384+np.cos(t)*326,384+np.sin(t)*326),4 if k%5 else 12,C('24303f'))
for t,l,w in ((-1.2,170,18),(-1.9,270,11)): line(a,(384,384),(384+np.cos(t)*l,384+np.sin(t)*l),w,C('24303f'))
cv2.circle(a,(384,384),22,tuple(map(float,C('d9b45a'))),-1,cv2.LINE_AA); sv('clock',a)
def scene(n,sky,sun,hills,seed):
    q=np.random.default_rng(seed); a=np.zeros((480,640,3),np.float32); yy=np.linspace(0,1,480)[:,None,None]; a[:]=C(sky[0])*(1-yy)+C(sky[1])*yy; cv2.circle(a,(int(q.integers(120,520)),130),44,tuple(map(float,C(sun))),-1,cv2.LINE_AA)
    for k,c in enumerate(hills): b=230+k*70; p=[(0,480)]+[(x,b+q.uniform(-60,40)) for x in range(0,641,64)]+[(640,480)]; poly(a,[p[0]]+list(curve(p[1:-1],6,False))+[p[-1]],C(c))
    cv2.rectangle(a,(0,0),(639,479),tuple(map(float,C('c99a3f'))),34); cv2.rectangle(a,(14,14),(625,465),tuple(map(float,C('f3d68a'))),5); sv(n,cv2.GaussianBlur(a,(0,0),.8))
scene('paintA',['6fb4e0','fbe4c0'],'fff0b0',['7aa86a','4f8a5a','2f6a4a'],1); scene('paintB',['2f3f7a','e8905a'],'ffd98a',['8a5a7a','5a3f6a','2f2a4a'],2); scene('paintC',['f0b8a0','fdf0d0'],'ff8a5a',['c98a5a','9a5a3f','5a3a34'],3)
a=np.ones((900,640,3),np.float32)*C('c9932f'); cv2.rectangle(a,(20,20),(619,879),tuple(map(float,C('f2cf6a'))),12); cx=320
for s in (-1,1):
    for k in range(9): poly(a,curve([(cx+s*40,470+k*4),(cx+s*(260-k*14),330+k*42),(cx+s*(230-k*14),360+k*42),(cx+s*46,510+k*4)],6),C(['2f7f9f','c94f3a','f7e2a0'][k%3]))
cv2.ellipse(a,(cx,470),(74,110),0,0,360,tuple(map(float,C('1f6f8a'))),-1,cv2.LINE_AA); cv2.ellipse(a,(cx,350),(52,40),0,0,360,tuple(map(float,C('17505f'))),-1,cv2.LINE_AA); cv2.circle(a,(cx,250),58,tuple(map(float,C('e8622f'))),-1,cv2.LINE_AA); line(a,(cx,390),(cx,576),6,C('0f3a48')); sv('scarabdoor',a)
# leaves for new trees
leafset('pine',['2f6a50','3f8060','25583f','4f9470'],620,40,None,5); leafset('pinesnow',['e8f2fb','cfe2f0','4f8a72','f8fcff','3a705a'],560,40,None,6); leafset('sakura',['f9c3d6','f3a3c0','fde0ea','ee8fb2'],620,30,None,7); leafset('autumn',['e0862f','c9542a','f0b040','a83f24'],520,40,None,8); leafset('cypress',['3f6a3f','2f5534','527f4a'],700,30,None,9); leafset('wisteria',['a98ad8','8a6ac8','c8b2ee','7fae5a'],560,28,None,10); leafset('dryleaf',['9ab05a','7f9a48','b8c878'],480,40,None,11); leafset('heliconia',['3f9a4a','58b85a','2f7f3f'],420,46,['ff5a3a','ff8a2a','ff3f5f'],12)
print('ok')
