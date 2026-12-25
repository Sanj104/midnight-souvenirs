from kitlib import *
def spyr(n,b,t,H,st,house):
    def f(S):
        P=tier(S,n,b,t,H,'palemoss','carving',4.); w=b*.22; stairs(S,-w,w,0,H,b+H*.55,t-.1,max(10,int(H/.42)),'palestone',3.); [S.box(s*w-.35+(s>0)*0,s*w+.35,0,1.2,b+H*.55-1,b+H*.55+1,'carving',2) for s in(-1,1)]
        for s in(-1,1): F=[(s*w,0,b+H*.55+.6),(s*w,H+.6,t),(s*w,H-.9,t-.4),(s*w,-.6,b+H*.55-1)]; [S.face([(x+k*.35,y,z) for x,y,z in F][::(1 if k>0 else -1)],'palestone',None,3) for k in(-1,1)]; S.face([(s*w-.35,0,b+H*.55+.6),(s*w+.35,0,b+H*.55+.6),(s*w+.35,H+.6,t),(s*w-.35,H+.6,t)],'palestone',None,3)
        if house: q=t*.62; S.box(-q,q,H,H+4.2,-q,q*.6,'palemoss',3); S.box(-q-.3,q+.3,H+4.2,H+5.2,-q-.3,q*.6+.3,'carving',3); S.box(-q*.7,q*.7,H+5.2,H+7,-q*.7,q*.2,'carving',3); [pan(S,x*q*.55,H,q*.6,1.3,2.8,0,'darkdoor') for x in(-1,0,1)]; [lamp(x*q*.8,H+2,q*.6+1,'fire',.5) for x in(-1,1)]
        pass
    return f
prefab('mpyramid',spyr(9,19,7,18,1,True),1536,0,[['box',0,0,19*(1-i*.0)-i*1.5,19-i*1.5,2*(i+1)-.35] for i in range(9)][::1]+[['box',0,-1.0,4.4,3.5,22.5]]+[['box',0,19.5+i,3.8,.5,round((28.9-20-i)*18/22-.45,2)] for i in range(8)],[[0,0,19-1.5*i,19-1.5*i,2*(i+1),2*(i+1)] for i in range(9)]+[[0,(19+9.9+6.9)/2,4.1,(19+9.9-6.9)/2,0,18]])
prefab('mtemple',spyr(4,9,5,5.2,1,True),1024,0,[['box',0,0,9-i*1.33,9-i*1.33,1.3*(i+1)-.35] for i in range(4)]+[['box',0,-.5,3.2,2.5,9.4]]+[['box',0,9.5,1.7,.5,.94]],[[0,0,9-1.33*i,9-1.33*i,1.3*(i+1),1.3*(i+1)] for i in range(4)]+[[0,(9+2.86+4.9)/2,1.98,(9+2.86-4.9)/2,0,5.2]])
def serpent(S): # carved feathered-serpent head, our own design
    S.box(-1.6,1.6,-.4,.9,-2.4,.6,'carving',2); S.box(-1.2,1.2,.9,1.7,-2.2,1.6,'palemoss',2); S.box(-1.05,1.05,.0,.55,.4,2.2,'palemoss',2); S.box(-1.05,1.05,1.0,1.9,1.2,2.5,'carving',1.5); [S.lathe((s*.75,1.95,1.2),[(.34,-.2),(.38,.05),(.2,.3),(0,.36)],'jade',12) for s in(-1,1)]; [S.lathe((s*(.3+.5*(i%2)),1.0,2.3-.25*(i//2)),[(0,-.55),(.12,0)],'cream',6) for i in range(4) for s in(-1,1)]; cloth(S,[(-.2,.7,1.8),(.2,.7,1.8),(.35,.2,3.4),(-.35,.2,3.4)],'redcloth')
    [S.box(-1.5+i*.6,-1.05+i*.6,1.7,2.9-.2*abs(i-2.2),-2.2,-1.7,'carving',1) for i in range(5)]
prefab('serpent',serpent,512,.03,[['box',0,-.6,1.7,2.4,2.5]])
def stela(S): S.box(-.8,.8,-.6,3.6,-.25,.25,'carving',2.4); S.lathe((0,3.6,0),[(0,0)],'carving') if 0 else S.box(-.6,.6,3.6,4.0,-.25,.25,'carving',2.4); leaf(.7,.4,.3,.6,'leaf_dark'); leaf(-.5,3.9,.1,.5,'leaf_vine')
prefab('stela',stela,256,.04,[['box',0,0,.9,.4,3.6]])
def casam(w,d,col,th):
    def f(S):
        S.box(-w/2,w/2,-.3,3.0,-d/2,d/2,col,3); S.box(-w/2-.05,w/2+.05,-.3,.6,-d/2-.05,d/2+.05,'coralwood' if col!='pinkplaster' else 'bluewood',2)
        if th: gable(S,-w/2,w/2,-d/2,d/2,3,5.6,'thatch',.8,col)
        else: [S.box(a,b,3,3.5,c,e,col,3) for a,b,c,e in((-w/2,w/2,d/2-.2,d/2),(-w/2,w/2,-d/2,-d/2+.2),(-w/2,-w/2+.2,-d/2,d/2),(w/2-.2,w/2,-d/2,d/2))]; S.box(-w/2+.1,w/2-.1,2.98,3.04,-d/2,d/2,'terracotta')
        [win(S,x,1.1,d/2,.9,1.1,0,'w_grid','whitewood',True,'bluewood' if col!='ochre' else 'greenwood',.55) for x in(-w*.32,w*.32)]; pan(S,0,0,d/2,1.05,2.1,0,'door_blue' if col!='ochre' else 'door_green'); bx(S,0,2.1,2.25,d/2,1.4,.1,0,'whitewood'); [win(S,s*w/2,1.1,0,.9,1.1,1 if s>0 else 3,'w_grid','whitewood') for s in(-1,1)]; [pot(S,s*(w/2-.4),d/2+.5,0,.32,'leaf_vine',1.5) for s in(-1,1)]; lantern(S,.95,1.7,d/2+.2,.5)
        [cloth(S,[(-w/2+.3+i*.6,2.9,d/2+.4),(-w/2+.75+i*.6,2.9,d/2+.4),(-w/2+.75+i*.6,2.55,d/2+.42),(-w/2+.52+i*.6,2.4,d/2+.42),(-w/2+.3+i*.6,2.55,d/2+.42)][:4],['fruitr','fruity','greencloth','bluecloth','purplecloth'][i%5]) for i in range(int(w/.62))]
    return f
for n,a in(('casitaA',(6,5,'ochre',False)),('casitaB',(6.4,5,'pinkplaster',False)),('casitaC',(5.8,5,'plaster',True)),('casitaD',(6.4,5,'bluewallp',True))): prefab(n,casam(*a),768,.02,[['box',0,0,a[0]/2+.1,a[1]/2+.1,5]])
def lily(S): [S.lathe((x,.03,z),[(0,0),(r,.02)][::-1],'lilypad',12) for x,z,r in((0,0,.6),(1.1,.4,.45),(-.7,.9,.5),(.3,-1.1,.55))]; [S.lathe((x,.05,z),[(.05,0),(.2,.12),(.1,.2),(0,.12)],'coralp',8) for x,z in((.1,.1),(-.7,.9))]
prefab('lily',lily,0,0)
def ballwall(S): S.box(-11,11,-.5,3.4,-1.4,1.4,'palemoss',3); S.box(-11.2,11.2,3.4,4.0,-1.6,1.6,'carving',2); tube(S,[(1.0*math.cos(a),2.6+.75*math.sin(a),1.75) for a in [i*PI/8 for i in range(17)]],[.22]*17,'carving',8)
prefab('ringwall',ballwall,512,.03,[['box',0,0,11.1,1.6,4]])
def cavewell(S):   # rim of the sunken pool
    for i in [q for q in range(16) if q not in(3,4,5)]: a=-i*PI/8; rounded(S,(7*math.cos(a),.2,7*math.sin(a)),1.7,1.0,1.4,'palemoss',i,10,7); leaf(7.4*math.cos(a),1.3,7.4*math.sin(a),.8,'leaf_dark') if i%2 else None
    S.lathe((0,.35,0),[(6.6,0),(0,0)],'glowpool',24); lamp(0,1.5,0,'cold',.3)
prefab('cenote',cavewell,512,0,[['cyl',7*math.cos(i*PI/8),7*math.sin(i*PI/8),1.2,1.0] for i in range(16) if i not in(11,12,13)],[[0,0,5.4,5.4,.4,.4]])
def jaguarS(S):
    S.box(-1,1,-.3,.7,-1.4,1.4,'carving',2); rounded(S,(0,1.6,-.3),.62,.7,1.0,'jade',1,14,9,.04); [tube(S,[(s*.36,1.6,.4),(s*.38,1.0,.7),(s*.38,.75,.95)],[.24,.18,.2],'jade',8) for s in(-1,1)]; rounded(S,(0,2.45,.55),.45,.42,.46,'jade',2,12,8,.03); S.box(-.24,.24,2.18,2.42,.85,1.12,'jade'); [S.lathe((s*.3,2.75,.4),[(.14,0),(0,.24)],'jade',7) for s in(-1,1)]; [S.lathe((s*.2,2.55,.98),[(0,-.07),(.07,0),(0,.07)],'glowgold',8) for s in(-1,1)]; [S.lathe((s*.14,2.18,1.05),[(0,-.24),(.05,0)],'cream',6) for s in(-1,1)]
prefab('jaguar_s',jaguarS,512,.02,[['box',0,0,1,1.4,3]])
def mtomb(S):
    room(S,22,32,9,'carving','mossstone','palemoss',4.); [col(S,s*7,z,0,9,.7,'carving') for s in(-1,1) for z in(-10,-2,6)]; [(S.lathe((s*4.6,0,z),[(.6,0),(.4,.3),(.4,.9),(.8,1.2),(.6,1.2),(0,1.0)],'palemoss',10),flame(S,s*4.6,1.05,z,1.2)) for s in(-1,1) for z in(-11,-1)]
    [stairs(S,-4,4,0,1.5,-9,-12,5,'palestone')]; S.box(-6,6,0,1.5,-16,-12,'palestone',3); S.lathe((0,4.6,-15.6),[(0,0)],'gold') if 0 else None; pts=[(2.4*math.cos(i*PI/12),4.9+2.4*math.sin(i*PI/12),-15.7) for i in range(24)]; S.face(pts,'calendar',[(.5+.5*math.cos(i*PI/12),.5+.5*math.sin(i*PI/12)) for i in range(24)])
prefab('room_mtomb',mtomb,1024,0,walls(22,32,9)+[['cyl',s*7,z,.9,9] for s in(-1,1) for z in(-10,-2,6)],[[0,0,11,16,0,0],[0,-10.5,4,1.5,0,1.5],[0,-14,6,2,1.5,1.5]])
prefab('boatm',lambda S:(hull(S,0,0,0,1.4,'coralwood'),S.box(-1.4,1.4,1.7,1.8,-.8,.8,'fruity',1),[S.rod((x,.4,z),(x,1.75,z),.04,'whitewood',5) for x in(-1.3,1.3) for z in(-.7,.7)]),0,0,[['box',0,0,2.2,.9,1.4]])
finish('kit_mexico')
