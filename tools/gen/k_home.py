from kitlib import *
def home(S):    # the family house on the hill above the harbour
    S.box(-7,7,-.6,.4,-5.4,5.4,'greystone',3); S.box(-6.6,6.6,.4,6.6,-5,5,'cream',3); gable(S,-6.6,6.6,-5,5,6.6,11.2,'rooftile',.7,'cream'); S.box(-2.6,2.6,.4,8.6,4.8,6.4,'cream',3); gable(S,-6.4,-4.7,-2.6,2.6,8.6,10.9,'rooftile',.4,'cream',.14,None,'z') if 0 else gable(S,-6.4,0,-2.6,2.6,8.6,10.9,'rooftile',.4,'cream',.14,None,'z')
    grid(S,13.2,10,6.2,2,5,'w_four','whitewood','bluewood',1.3,1.05,1.5,True,(2,)); pan(S,0,.4,6.4,1.3,2.4,0,'door_blue',.03); [win(S,x,4.4,6.4,.9,1.4,0,'w_four','whitewood',True,None,.52) for x in(-1.4,0,1.4)]; win(S,0,8.0,6.4,1.0,1.1,0,'w_diamond','whitewood',on=.6); S.box(-3,3,.0,.4,6.4,8.6,'planks',2); [col(S,s*2.6,8.3,.4,2.7,.13,'whitewood',seg=10) for s in(-1,1)]; S.face([(-3.1,3.1,8.8),(3.1,3.1,8.8),(3.1,3.7,6.4),(-3.1,3.7,6.4)],'rooftile',[(0,0),(2.6,0),(2.6,1),(0,1)]); S.box(3.6,4.6,9,12.4,-1.6,-.6,'brick',2)
    lantern(S,1.1,2.0,6.6,.5); [leaf(-6.4+.3*math.sin(k),.8+k*.5,5.2,.6,'wisteria') for k in range(11)]; [leaf(-6+k*.6,5.6+.3*math.sin(k*2),5.2,.55,'wisteria') for k in range(7)]; [pot(S,x,8.2,.4,.32,'leaf_mix',1.4) for x in(-2.1,2.1)]
prefab('homehouse',home,1024,.015,[['box',0,0,6.8,5.2,9],['box',0,5.6,2.7,.9,9]],[[0,7.5,3,1.1,.4,.4]])
def nb(w,d,h,col,sh):
    def f(S): S.box(-w/2,w/2,-.4,h,-d/2,d/2,col,3); gable(S,-w/2,w/2,-d/2,d/2,h,h+2.6,'rooftile',.5,col); grid(S,w,d,h,2 if h>4.4 else 1,3,'w_four','whitewood',sh,1.1,.95,1.3,True,(1,)); pan(S,0,0,d/2,1.05,2.2,0,'door_red'); S.box(-1,1,-.1,.12,d/2,d/2+1.2,'greystone'); lantern(S,1,1.7,d/2+.25,.5); [pot(S,s*1.6,d/2+.5,0,.32,'leaf_vine',1.4) for s in(-1,1)]
    return f
for n,a in(('nbA',(7,6,5.8,'ochre','greenwood')),('nbB',(6.4,6,3.4,'wallblue','whitewood')),('nbC',(7,6,5.8,'pinkplaster','bluewood')),('nbD',(6.4,6,3.4,'wallmint','whitewood'))): prefab(n,nb(*a),768,.015,[['box',0,0,a[0]/2+.1,a[1]/2+.1,a[2]+2]])
def treehouse(S):
    S.lathe((0,-.5,0),[(1.3,0),(.8,1.4),(.7,6),(.5,9)],'bark',12,3); S.box(-2.4,2.4,4.2,4.4,-2.2,2.2,'planks',2); S.box(-1.7,1.7,4.4,6.6,-1.6,.6,'greywood',2); gable(S,-1.7,1.7,-1.6,.6,6.6,7.9,'redwood',.4,'greywood'); win(S,-.9,5,.6,.7,.7,0,'w_four','whitewood',on=.5); pan(S,.6,4.4,.6,.8,1.6,0,'door_green'); [S.rod((-1.8,.3+i*.5,2.2),(-1.0,.3+i*.5,2.2),.05,'woodl',5) for i in range(9)]; [S.rod((x,0,2.3),(x,4.8,2.2),.05,'woodl',5) for x in(-1.8,-1)]; [leaf(3.4*math.cos(a)*r,7.6+r*1.2+.6*math.sin(a*3),3.2*math.sin(a)*r,2.0,'leaf') for a in [i*.9 for i in range(7)] for r in(.5,1.1)]
prefab('treehouse',treehouse,512,0,[['cyl',0,0,1.0,8]])
prefab('swing',lambda S:([S.rod((s*1.6,0,z),(s*1.4,2.6,0),.07,'redwood',6) for s in(-1,1) for z in(-.8,.8)],S.rod((-1.6,2.6,0),(1.6,2.6,0),.08,'redwood',7),[S.rod((x,2.6,0),(x,.6,.0),.018,'rope',4) for x in(-.9,-.3,.4,1.0)],[S.box(x,x+.7,.55,.62,-.16,.16,'woodl',1) for x in(-.95,.35)]),256,0,[['cyl',-1.5,0,.4,2],['cyl',1.5,0,.4,2]])
prefab('picket',lambda S:([S.face([(-2+i*.33,0,.0),(-1.8+i*.33,0,.0),(-1.8+i*.33,.8,0),(-1.9+i*.33,.95,0),(-2+i*.33,.8,0)][::s],'whitewood',None,1) for i in range(12) for s in(-1,1)],S.box(-2,2,.25,.33,-.04,-.0,'whitewood',1),S.box(-2,2,.6,.68,-.04,-.0,'whitewood',1)),0,0,[['box',0,0,2,.12,1]])
prefab('postbox',lambda S:(S.rod((0,0,0),(0,1.1,0),.05,'woodd',6),S.box(-.2,.2,1.05,1.4,-.32,.32,'redpaint',1)),0,0)
def quay(S): S.box(-10,10,-6,1.2,-3,3,'greystone',3); [S.lathe((x,1.2,2.4),[(.18,0),(.16,.5),(.26,.6),(.2,.75),(0,.75)],'iron',10) for x in(-8,-3,3,8)]
prefab('quay',quay,256,0,[],[[0,0,10,3,1.2,1.2]])
def toy(S): S.box(-.5,.5,0,1.0,-.5,.5,'fruitr',1); S.box(.55,1.4,0,.85,-.4,.45,'bluecloth',1); S.box(-.2,.7,1.0,1.8,-.4,.4,'fruity',1); S.lathe((1.7,.4,.9),[(0,-.4)]+[(.4*math.sin(i*PI/8),-.4*math.cos(i*PI/8)) for i in range(1,8)]+[(0,.4)],'fruitg',12)
prefab('toys',toy,256,.05,[['box',.4,0,1.1,.6,1]])
def attic(S):
    room(S,18,26,9,'planks','floor','darkwood',3.); 
    for s in(-1,1): S.face([(s*9,2.6,13),(s*9,2.6,-13),(s*1,8.9,-13),(s*1,8.9,13)][::s],'planks',None,3)
    [S.rod((-9,2.7,z),(0,8.8,z),.16,'darkwood',6) for z in(-12,-6,0,6,12)]; [S.rod((9,2.7,z),(0,8.8,z),.16,'darkwood',6) for z in(-12,-6,0,6,12)]; pan(S,0,3.0,-13,3.6,3.6,0,'moonwin',.05); q=random.Random(5)
    for i in range(14): x=q.choice((-1,1))*q.uniform(5.2,7.6); z=q.uniform(-11,11); s=q.uniform(.4,.8); S.box(x-s,x+s,0,s*1.5,z-s*.8,z+s*.8,['suitcase','planks','redwood','bluewood'][i%4],1)
    S.face([(-3,.02,3),(3,.02,3),(3,.02,-5),(-3,.02,-5)],'rug',[(0,0),(1,0),(1,1),(0,1)]); S.box(-1,1,0,.9,-9.5,-8.3,'woodd',1); S.box(-.5,.5,.9,1.0,-9.2,-8.6,'cream',1); lamp(0,2.4,-8.6,'lantern',-1); lamp(-5,2,4,'cold',-1); lamp(5,2,4,'violet',-1)
prefab('room_attic',attic,1024,.0,walls(17,26,9),[[0,0,9,13,0,0]])
# little islands of every place you visited, for the nightmare
def piece(f): return f
finish('kit_home')
