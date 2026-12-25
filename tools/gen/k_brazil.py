from kitlib import *
def plankhouse(w,d,col,roof,stil):
    def f(S):
        y=stil; S.box(-w/2-.8,w/2+.8,y-.2,y,-d/2-.4,d/2+1.8,'planks',2); [S.rod((x,-2,z),(x,y,z),.14,'woodd',7) for x in np.linspace(-w/2-.4,w/2+.4,4) for z in(-d/2,d/2+1.4)]
        S.box(-w/2,w/2,y,y+2.9,-d/2,d/2,col,2.2); gable(S,-w/2,w/2,-d/2,d/2,y+2.9,y+5.0,roof,.9,col); [win(S,x,y+1,d/2,.9,1.1,0,'w_four','whitewood',True,'greenwood',.55) for x in(-w*.3,w*.3)]; pan(S,0,y,d/2,1.,2.1,0,'door_blue'); [win(S,s*w/2,y+1,0,.9,1.1,1 if s>0 else 3,'w_four','whitewood',True,'greenwood') for s in(-1,1)]
        [S.rod((x,y,d/2+1.7),(x,y+2.6,d/2+1.7),.07,'woodl',6) for x in(-w/2-.7,-1.1,1.1,w/2+.7)]; [S.rod((a,y+.9,d/2+1.7),(b,y+.9,d/2+1.7),.05,'woodl',5) for a,b in((-w/2-.7,-1.1),(1.1,w/2+.7))]
        stairs(S,-1.,1.,-.1,y,d/2+1.8+y*1.4,d/2+1.8,max(2,int(y/.25)),'planks'); pot(S,-w/2,d/2+1.2,y,.3,'heliconia',1.4); pot(S,w/2,d/2+1.2,y,.3,'heliconia',1.4); lantern(S,1.4,y+1.7,d/2+1.5,.52)
        [leaf(-w/2-.6+k*.4,y+2.6,d/2+1.9,.4,'leaf_vine') for k in range(4)]; cloth(S,[(-w/2-.5,y+.9,d/2+.6),(-1.4,y+.9,d/2+1.2),(-1.4,y+.6,d/2+1.4),(-w/2-.5,y+.6,d/2+.9)],'fruito')
    return f
for n,a in(('stiltA',(5.6,4.6,'yellowwood','thatch',1.6)),('stiltB',(6.2,5,'bluewood','rooftile',1.2)),('stiltC',(5.2,4.4,'coralwood','thatch',1.6)),('stiltD',(6.6,5,'greenwood','rooftile',.8))): prefab(n,plankhouse(*a),768,.015,[['box',0,0,a[0]/2+.1,a[1]/2+.1,a[4]+3]],[[0,a[1]/2+.9,a[0]/2+.8,.95,a[4],a[4]],[0,a[1]/2+1.8+a[4]*.7,1.05,a[4]*.7,0,a[4]]])
def gtree(S,hollow=False):    # giant forest tree with wall-like roots
    H=26; q=random.Random(4)
    S.lathe((0,-1,0),[(3.6,0),(2.9,3),(2.3,9),(2.1,18),(1.7,H)],'bark',16,3.)
    for i in range(9):
        a=i*PI*2/9+.2; 
        if hollow and abs(((a-PI*1.5+PI)%(2*PI))-PI)<.55: continue
        c,s=math.cos(a),math.sin(a); tube(S,[(1.6*c,7,1.6*s),(3.2*c,3.4,3.2*s),(5.2*c,1.2,5.2*s),(8.4*c+q.uniform(-1,1),-.2,8.4*s+q.uniform(-1,1)),(10.4*c,-1.2,10.4*s)],[1.1,1.2,.9,.55,.2],'bark',9,3.)
    for i in range(7): a=i*.9+.3; c,s=math.cos(a),math.sin(a); y=15+i*1.5; tube(S,[(1.4*c,y,1.4*s),(4*c,y+2.4,4*s),(7.5*c,y+4.2,7.5*s)],[.8,.5,.2],'bark',8,3.); [leaf(r*c+q.uniform(-1.4,1.4),y+4+q.uniform(-.6,1.6),r*s+q.uniform(-1.4,1.4),q.uniform(1.9,3.),'leaf_dark') for r in(5.5,8.2)]
    [leaf(q.uniform(-5,5),H+q.uniform(0,3),q.uniform(-5,5),3.2,'leaf') for _ in range(9)]
    for i in range(10): a=q.uniform(0,6.28); r=q.uniform(2.6,6); x,z=r*math.cos(a),r*math.sin(a); tube(S,[(x,19,z),(x+.3,12,z),(x-.2,q.uniform(2,7),z+.2)],[.06,.06,.03],'jungle',5)
    for i in range(12): a=q.uniform(0,6.28); r=q.uniform(3.4,6.5); x,z=r*math.cos(a),r*math.sin(a); S.lathe((x,.0,z),[(.06,0),(.08,.35),(.34,.42),(.26,.6),(0,.68)],'glowshroom',9); i%4==0 and lamp(x,.7,z,'cold',.6)
    if hollow: S.lathe((0,-.4,0),[(0,0)],'bark') if 0 else None; S.face([(-1.5,0,-3.42),(1.5,0,-3.42),(1.2,2.8,-3.0),(0,3.9,-2.8),(-1.2,2.8,-3.0)][::-1],'glowhollow',None,2); lamp(0,1.8,-4.4,'lantern',.5)
prefab('gianttree',gtree,1024,.0,[['cyl',0,0,3.4,20]]); prefab('hollowtree',lambda S:gtree(S,True),1024,0,[['cyl',0,.2,3.2,20]])
def shroom(S): [S.lathe((x,-.1,z),[(.07*k,0),(.09*k,.6*k),(.5*k,.7*k),(.4*k,1.*k),(0,1.15*k)],'glowshroom',11) for x,z,k in((0,0,1.4),(.8,.3,.9),(-.6,.5,.7),(.2,-.8,1.))]; lamp(0,1.6,0,'cold',.6)
prefab('shroom',shroom,256,0,[['cyl',0,0,.3,1]])
def flower(S): [leaf(x,.5+.2*(i%2),z,.7,'heliconia') for i,(x,z) in enumerate(((0,0),(.7,.3),(-.6,.4),(.1,-.7)))]; [tube(S,[(x,0,z),(x+.1,1.2,z),(x+.25,1.8,z+.1)],[.04,.05,.02],'coralp',6) for x,z in((0,0),(.5,.3),(-.4,-.3))]
prefab('helico',flower,0,0)
def tower(S): # lookout in the canopy
    for x in(-1.6,1.6):
        for z in(-1.6,1.6): S.rod((x*1.3,-.5,z*1.3),(x,8,z),.16,'woodd',7)
    S.box(-2.3,2.3,8,8.2,-2.3,2.3,'planks',2); hip(S,-2.1,2.1,-2.1,2.1,11,13.4,'thatch',.7); [S.rod((x,8.2,z),(x,11,z),.1,'woodl',6) for x in(-2,2) for z in(-2,2)]; [S.rod(a,b,.06,'woodl',5) for a,b in(((-2,9.1,2),(2,9.1,2)),((-2,9.1,-2),(2,9.1,-2)),((2,9.1,-2),(2,9.1,2)))]
    [S.rod((-1.9,.4+i*.62,1.9),(-.9,.4+i*.62,1.9),.05,'woodl',5) for i in range(13)]; [S.rod((x,0,2.0),(x,8.6,1.8),.06,'woodl',5) for x in(-1.9,-.9)]; lamp(0,9.6,0,'lantern',.52)
prefab('lookout',tower,512,0,[['box',0,0,1.9,1.9,3]])
def canoe(S): [S.face(p,'redwood',None,2) for s in(-1,1) for i in range(8) for p in([(-3+i*.75,-.1,0),(-2.25+i*.75,-.1,0),(-2.25+i*.75,.45,s*.55*math.sin(PI*(i+1)/8)),(-3+i*.75,.45,s*.55*math.sin(PI*i/8))][::s],[(-3+i*.75,-.05,0),(-2.25+i*.75,-.05,0),(-2.25+i*.75,.45,s*.5*math.sin(PI*(i+1)/8)),(-3+i*.75,.45,s*.5*math.sin(PI*i/8))][::-s])]; S.box(-.8,-.6,.3,.36,-.45,.45,'planks',1); S.box(.7,.9,.3,.36,-.45,.45,'planks',1)
prefab('canoe',canoe,256,0,[['box',0,0,2.6,.5,.6]])
def falls(S):  # wide waterfall made of moving sheets, on a rock wall
    for i in range(16): x=-24+i*3; b=1.6*math.sin(i*1.7); S.face([(x,0,b),(x+3,0,1.6*math.sin((i+1)*1.7)),(x+3,20,-3+.6*math.sin((i+1)*1.7)),(x,20,-3+.6*b)],'falls',[(i,0),(i+1,0),(i+1,4),(i,4)]) if i%5!=4 else rounded(S,(x+1.5,8,-2),2.4,12,2.6,'rock',i,10,7)
    S.box(-28,28,-2,19.6,-12,-3.6,'rock',5); [rounded(S,(-26+i*5.2,.4,3+1.4*math.sin(i*2.3)),1.8,1.4,1.5,'rock',i,9,6) for i in range(11)]; [leaf(-26+i*3.4,20.4,-4+math.sin(i),1.8,'leaf') for i in range(16)]
prefab('falls',falls,1024,0,[['box',-14,-7,13.8,4,22],['box',14,-7,13.8,4,22]])
def rootroom(S):
    room(S,24,30,10,'bark','jungle','bark',4.); q=random.Random(3)
    for i in range(22): a=i*PI*2/22; c,s=math.cos(a),math.sin(a); tube(S,[(11*c,0,14*s),(10.2*c,4,13*s),(6*c,9,8*s),(2*c,10,2*s)],[.8,.6,.45,.3],'bark',8,3.)
    [S.lathe((x,0,z),[(.1,0),(.14,.9),(.7,1.05),(.5,1.5),(0,1.7)],'glowshroom',12) for x,z in((-7,-8),(6,-5),(-6,5),(7,8),(-3,-11),(4,-11))]; [lamp(x,2,z,'cold',-1) for x,z in((-7,-8),(6,-5),(-6,5),(7,8))]; S.lathe((0,0,-10),[(2.6,0),(2.4,.5),(0,.5)],'bark',12); lamp(0,3,-10,'lantern',-1)
prefab('room_root',rootroom,1024,0,walls(20,26,10),[[0,0,12,15,0,0],[0,-10,2.3,2.3,.5,.5]])
finish('kit_brazil')
