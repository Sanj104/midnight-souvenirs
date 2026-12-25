from kitlib import *
def irimoya(S,x0,x1,z0,z1,y,h,mat='slate',ov=1.1):   # curved hip-and-ridge roof
    cx,cz=(x0+x1)/2,(z0+z1)/2; hx,hz=(x1-x0)/2,(z1-z0)/2; L=[(1.,ov,.0),(.72,ov*.45,.22),(.42,.1,.55)]
    q=lambda sx,sz,k:(cx+sx*(hx*(1-(1-L[k][0])*hz/hx*.9)+L[k][1]),y+h*L[k][2]+(.28 if k==0 else 0)*0,cz+sz*(hz*L[k][0]+L[k][1]))
    for k in range(2):
        for a,b in(((-1,1),(1,1)),((1,1),(1,-1)),((1,-1),(-1,-1)),((-1,-1),(-1,1))): A=[q(*a,k),q(*b,k),q(*b,k+1),q(*a,k+1)]; w=abs(A[1][0]-A[0][0])+abs(A[1][2]-A[0][2]); S.face(A,mat,[(0,k),(w/2.4,k),(w/2.4-.2,k+.9),(.2,k+.9)])
    S.face([q(-1,1,0),q(-1,-1,0),q(1,-1,0),q(1,1,0)],'woodd',None,2); X=q(1,1,2)[0]-cx; Zr=q(1,1,2)[2]-cz; gable(S,cx-X+.4,cx+X-.4,cz-Zr+.1,cz+Zr-.1,y+h*.55,y+h,mat,.35,'cream'); S.box(cx-X-.1,cx+X+.1,y+h-.08,y+h+.26,cz-.18,cz+.18,'slate',1)
    for a in((-1,1),(1,1),(1,-1),(-1,-1)): p=q(*a,0); tube(S,[(p[0],p[1]+.02,p[2]),(p[0]+a[0]*.25,p[1]+.3,p[2]+a[1]*.25)],[.12,.04],'slate',6)
def machiya(w,d,h,fl,shop):
    def f(S):
        S.box(-w/2,w/2,-.3,.3,-d/2-.3,d/2+1.0,'greystone',2); S.box(-w/2,w/2,.3,h,-d/2,d/2,'cream',3); [S.box(x-.09,x+.09,.3,h,d/2-.02,d/2+.1,'darkwood',1) for x in np.linspace(-w/2,w/2,5)]; [S.box(-w/2,w/2,y,y+.16,d/2-.02,d/2+.12,'darkwood',1) for y in(.3,2.6,h-.2)]; [S.box(s*w/2-.06,s*w/2+.06,.3,h,-d/2,-d/2+.2,'darkwood') for s in(-1,1)]
        n=4
        for i in range(n):
            x=-w/2+w*(i+.5)/n; pan(S,x,.46,d/2,w/n-.2,2.1,0,'shoji_lit' if i not in(1,) else 'darkwood',.03)
            if fl>1: pan(S,x,3.5,d/2,w/n-.25,1.4,0,'shoji_lit',.03)
        lamp(0,1.6,d/2+1,'window',.5); fl>1 and lamp(1,4.2,d/2+.8,'upwin',.54); [pan(S,s*w/2,1,0,1.6,1.4,1 if s>0 else 3,'shoji_lit') for s in(-1,1)]
        if fl>1: hipl=[(-w/2-.5,2.75,d/2+1.3),(w/2+.5,2.75,d/2+1.3),(w/2+.2,3.25,d/2),(-w/2-.2,3.25,d/2)]; S.face(hipl,'slate',[(0,0),(w/2.4,0),(w/2.4,.6),(0,.6)]); S.face([(a,b-.1,c) for a,b,c in hipl][::-1],'woodd')
        irimoya(S,-w/2,w/2,-d/2,d/2,h,1.9,'slate',.8)
        if shop: [cloth(S,[(-1.6+i*.8,1.75,d/2+.2),(-.86+i*.8,1.75,d/2+.2),(-.86+i*.8,2.45,d/2+.2),(-1.6+i*.8,2.45,d/2+.2)],shop) for i in range(4)]
        for x in(-w/2+.3,w/2-.3): plan(S,x,2.05,d/2+.9)
        pot(S,w/2-.4,d/2+.7,.3,.26,'pine',1.4)
    return f
def plan(S,x,y,z,r=.24,m='glowlantern'): S.lathe((x,y,z),[(r*.45,0),(r,.1),(r*1.05,.28),(r,.46),(r*.45,.56)],m,12); S.lathe((x,y+.56,z),[(r*.5,0),(r*.5,.06),(0,.06)],'darkwood',10); S.lathe((x,y-.05,z),[(0,0),(r*.5,0),(r*.5,.05)],'darkwood',10); lamp(x,y+.2,z,'lantern',.47)
for n,a in(('machiyaA',(6.4,6,5.6,2,'bluecloth')),('machiyaB',(6,5.6,3.4,1,'redcloth')),('machiyaC',(7,6,5.8,2,None)),('machiyaD',(5.6,5.4,3.3,1,'greencloth'))): prefab(n,machiya(*a),768,.015,[['box',0,0,a[0]/2+.1,a[1]/2+.1,a[2]+2]])
def station(S):   # long wooden platform station
    S.box(-22,22,-1,1.1,-5,5,'greystone',3); S.box(-22,22,1.1,1.16,3.6,4.2,'fruity',2); S.box(-9,9,1.1,4.6,-4.6,-.6,'redwood',2.4); S.box(-9.1,9.1,1.1,1.9,-4.7,-.5,'darkwood',2); [win(S,x,2.2,-.6,1.5,1.3,0,'w_grid','cream',True,None,.5) for x in(-7,-4.4,4.4,7)]; pan(S,0,1.1,-.6,2.2,2.5,0,'shoji_lit'); pan(S,0,3.75,-.58,4,.7,0,'sign_moon'); irimoya(S,-9,9,-4.6,-.6,4.6,2.6,'slate',.9)
    [S.box(x-.13,x+.13,1.1,4.4,2.2,2.46,'redwood',1) for x in np.arange(-20,21,5)]; gable(S,-22,22,.4,4.6,4.4,5.3,'slate',.5); [plan(S,x,3.2,2.3) for x in np.arange(-17.5,20,5)]; [S.box(x-1,x+1,1.5,1.58,1.0,1.5,'woodl',1) for x in(-15,-11,11,15)]; [S.box(x+s*.8-.05,x+s*.8+.05,1.1,1.5,1.05,1.45,'iron',1) for x in(-15,-11,11,15) for s in(-1,1)]
    S.box(-2.2,2.2,2.2,3.0,3.0,3.1,'cream',1) if 0 else None; stairs(S,-24.6,-22,0,1.1,0,0,0,'greystone')
prefab('station',station,2048,0,[['box',0,-2.6,9.1,2.1,8]],[[0,0,22,5,1.1,1.1]]+[[s*23.4,0,1.5,3,.5,.5] for s in(-1,1)])
def loco(S):
    S.box(-8,3,.9,1.3,-1.3,1.3,'iron',2); S.rod((-7.6,2.4,0),(1.5,2.4,0),1.15,'trainblack',18); S.box(1.4,5,1.3,4.0,-1.45,1.45,'trainblack',2); S.box(1.1,5.4,4.0,4.25,-1.7,1.7,'trainblack',2); S.lathe((-6.4,3.4,0),[(.36,0),(.3,.9),(.52,1.3),(.4,1.32)],'trainblack',14); [S.lathe((x,3.4,0),[(.5,0),(.46,.4),(0,.7)],'gold',14) for x in(-3.6,-1.2)]
    S.face([(-7.62,2.4+1.1*math.sin(i*PI/9),1.1*math.cos(i*PI/9)) for i in range(18)][::-1],'iron',None,1); S.lathe((-7.9,3.5,0),[(.0,0),(.3,.0),(.3,.4),(0,.42)],'glowlantern',12); lamp(-9.4,3.2,0,'beacon',.4)
    for z in(-1.15,1.15):
        for x,r in((-6.2,.55),(-4,.95),(-1.8,.95),(.4,.95),(3.6,.55)): tube(S,[(x+r*math.cos(a),r+.05+r*math.sin(a),z) for a in [i*PI/8 for i in range(17)]],[.09]*17,'redpaint',6); [S.rod((x,r+.05,z),(x+r*math.cos(a),r+.05+r*math.sin(a),z),.04,'redpaint',5) for a in(0,1.05,2.1,3.14,4.2,5.2)]
        S.box(-4.2,.6,.9,1.02,z*1.12-.05,z*1.12+.05,'steel',1)
    [win(S,3.2,2.4,s*1.45,1.4,1.0,0 if s>0 else 2,'w_four','gold',False) for s in(-1,1)]; [S.rod((-8.4+i*0,.3+i*.2,-1+i*.0),(-8.4,.3+i*.2,1),.04,'iron',5) for i in range(4)]; S.lathe((-6.4,4.8,0),[(.0,0)],'iron') if 0 else None
prefab('loco',loco,768,0,[['box',-1.4,0,6.8,1.6,5]])
def coach(S):
    S.box(-8,8,.9,1.2,-1.4,1.4,'iron',2); S.box(-7.8,7.8,1.2,3.7,-1.4,1.4,'traingreen',2.2); S.box(-7.8,7.8,1.9,2.0,-1.44,1.44,'gold',1); S.lathe((0,0,0),[(0,0)],'iron') if 0 else None; gable(S,-7.8,7.8,-1.4,1.4,3.7,4.25,'trainblack',.18,'traingreen')
    [win(S,-6.6+i*1.65,2.25,s*1.4,1.1,.95,0 if s>0 else 2,'w_four','woodd',False,None,.45 if i%3==1 else None) for i in range(9) for s in(-1,1)]; [tube(S,[(x+.48*math.cos(a),.5+.48*math.sin(a),z) for a in [i*PI/8 for i in range(17)]],[.09]*17,'iron',6) for x in(-6.4,-5,5,6.4) for z in(-1.1,1.1)]
prefab('coach',coach,768,0,[['box',0,0,7.9,1.5,4.4]])
prefab('rail',lambda S:([S.box(-5+i*.8,-4.7+i*.8,-.02,.1,-1.5,1.5,'woodd',1) for i in range(13)],[S.box(-5,5.02,.1,.26,z-.06,z+.06,'steel',2) for z in(-1.05,1.05)]),0,0)
def torii(S): [S.lathe((s*2.4,-.4,0),[(.34,0),(.34,.7),(.26,.75),(.22,5.2)],'vermil',14) for s in(-1,1)]; S.box(-3.2,3.2,3.9,4.25,-.15,.15,'vermil',2); tube(S,[(-3.9,5.4,0),(-2,5.12,0),(0,5.05,0),(2,5.12,0),(3.9,5.4,0)],[.3,.27,.26,.27,.3],'vermil',4); tube(S,[(-4.1,5.68,0),(-2,5.38,0),(0,5.3,0),(2,5.38,0),(4.1,5.68,0)],[.22,.2,.2,.2,.22],'iron',4); S.box(-.35,.35,4.2,5.1,-.1,.18,'gold',1)
prefab('torii',torii,512,.0,[['cyl',-2.4,0,.35,5],['cyl',2.4,0,.35,5]])
def pagoda(S):
    S.box(-6,6,-.5,.8,-6,6,'greystone',3); stairs(S,-1.6,1.6,0,.8,7.2,6,4,'greystone'); y=.8
    for i in range(5): r=4.4-.55*i; S.box(-r,r,y,y+2.6,-r,r,'vermil',2.4); [pan(S,DIR[d][0][0]*r+DIR[d][1][0]*k,y+.3,DIR[d][0][2]*r+DIR[d][1][2]*k,1.2,1.7,d,'shoji_lit' if k else 'door_green') for d in range(4) for k in((-r*.55,0,r*.55) if i<4 else (0,))]; hip(S,-r,r,-r,r,y+2.6,y+4.1,'greentile',1.3,.12,'woodd'); [plan(S,s*(r+1),y+1.9,t*(r+1),.2) for s in(-1,1) for t in(-1,1)] if i<2 else None; y+=3.5
    S.lathe((0,y+.2,0),[(.3,0),(.12,.5),(.4,1),(.1,1.2),(.34,1.8),(.08,2),(.26,2.6),(.05,2.9),(0,4.6)],'gold',10)
prefab('pagoda',pagoda,1024,.015,[['box',0,0,4.6,4.6,18]],[[0,0,6,6,.8,.8],[0,6.6,1.6,.6,0,.8]])
def fox(S): S.box(-.7,.7,-.3,1.1,-.9,.9,'greystone',2); rounded(S,(0,1.75,-.15),.34,.62,.42,'palestone',1,12,8,.03); rounded(S,(0,2.55,.18),.26,.26,.3,'palestone',2,12,8,.02); S.lathe((0,2.5,.42),[(0,0)],'palestone') if 0 else tube(S,[(0,2.5,.35),(0,2.42,.68)],[.13,.04],'palestone',7); [S.lathe((s*.15,2.72,.12),[(.09,0),(0,.32)],'palestone',6) for s in(-1,1)]; [tube(S,[(s*.17,1.7,.15),(s*.17,1.15,.3)],[.12,.09],'palestone',7) for s in(-1,1)]; tube(S,[(0,1.3,-.45),(0,1.9,-.85),(0,2.7,-.7)],[.14,.24,.03],'palestone',8); S.lathe((0,2.14,.06),[(.36,0),(.4,.1),(.3,.22)],'redcloth',12); cloth(S,[(-.2,2.2,.42),(.2,2.2,.42),(.14,1.6,.5),(-.14,1.6,.5)],'redcloth')
prefab('foxstatue',fox,256,.02,[['box',0,0,.75,.9,3]])
def stonelamp(S): S.lathe((0,-.2,0),[(.45,0),(.45,.3),(.2,.4),(.17,1.2),(.4,1.35),(.4,1.45),(.26,1.45)],'greystone',6,1); S.lathe((0,1.25,0),[(.24,0),(.24,.34)],'glowlantern',6); S.lathe((0,1.58,0),[(.55,0),(.2,.3),(.1,.5),(0,.6)],'greystone',6,1); lamp(0,1.4,0,'lantern',.48)
prefab('stonelamp',stonelamp,256,.02,[['cyl',0,0,.4,2]])
def lampline(S): [S.rod((s*5,0,0),(s*5,4,0),.09,'redwood',7) for s in(-1,1)]; pts=[(-5+i*1.0,3.9-1.0*math.sin(i*PI/10),0) for i in range(11)]; tube(S,pts,[.02]*11,'iron',4); [plan(S,x,y-.62,0,.26,['glowlantern','glowlanternr'][i%2]) for i,(x,y,z) in enumerate(pts[1:-1])]
prefab('lampline',lampline,0,0,[['cyl',-5,0,.15,4],['cyl',5,0,.15,4]])
prefab('zenbridge',lambda S:([S.box(-5+i*.5,-4.55+i*.5,1.9*math.sin(PI*(i+.5)/20)-.05,1.9*math.sin(PI*(i+.5)/20)+.08,-1.6,1.6,'vermil',1) for i in range(20)],[tube(S,[(-5+i,1.9*math.sin(PI*i/10)+.95,z) for i in range(11)],[.08]*11,'vermil',6) for z in(-1.55,1.55)],[S.rod((-5+i*1.25,1.9*math.sin(PI*i/8)-.6,z),(-5+i*1.25,1.9*math.sin(PI*i/8)+1.05,z),.08,'vermil',6) for i in range(9) for z in(-1.55,1.55)]),512,0)
def carriage(S):
    room(S,7,40,4.2,'redwood','floor','cream',3.); [win(S,s*3.5,1.4,-17+i*3.4,2.2,1.5,3 if s>0 else 1,'nightsky','gold',False) for s in(-1,1) for i in range(11)]; 
    for s in(-1,1):
        for i in range(11): z=-17+i*3.4; S.box(s*2.4-.9,s*2.4+.9,0,.55,z-.6,z+.6,'redseat',1); S.box(s*2.4-.9,s*2.4+.9,.55,1.4,z+.4,z+.62,'redseat',1)
    [(plan(S,0,3.2,z),) for z in(-16,-10,-4,2,8,14)]; [S.rod((s*1.5,3.5,-20),(s*1.5,3.5,20),.04,'gold',5) for s in(-1,1)]; pan(S,0,0,-20,1.7,3.0,0,'door_red')
prefab('room_train',carriage,1024,0,walls(7,40,4)+[['box',s*2.5,-17+i*3.4,1.0,.65,1.0] for s in(-1,1) for i in range(11)],[[0,0,3.5,20,0,0]])
finish('kit_japan')
