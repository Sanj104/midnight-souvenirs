from kitlib import *
def thatch(S,c,r,y,h,n=20,lay=3):
    for k in range(lay): a=k/lay; b=(k+1)/lay; S.lathe((c[0],y,c[1]),[(r*(1-a)*1.04+.05,h*a-.14),(r*(1-b)+.04 if k<lay-1 else 0,h*b)],'thatch',n,2.)
    S.lathe((c[0],y-.15,c[1]),[(r*1.02,0),(r*.7,.25)],'thatch',n) ; S.lathe((c[0],y+h-.1,c[1]),[(.12,0),(.05,.4),(0,.6)],'woodd',8)
def villa(S):    # round white water villa with a tall thatched roof, a deck and steps to the sea
    S.lathe((0,-.35,0),[(4.6,0),(4.6,.35),(0,.35)],'planks',20,2.)
    for i in range(9): a=i*PI*2/9; S.rod((4*math.cos(a),-7,4*math.sin(a)),(4*math.cos(a),-.3,4*math.sin(a)),.16,'woodd',7)
    S.lathe((0,0,-.6),[(2.9,0),(2.9,2.7)],'cream',20,3.); thatch(S,(0,-.6),4.0,2.6,3.4)
    pan(S,0,0,2.3,1.3,2.2,0,'door_blue'); bx(S,0,2.2,2.32,2.3,1.6,.12,0,'woodl')
    for s in(-1,1): S.box(s*1.62-.42,s*1.62+.42,1.,2.0,1.72,1.85,'whitewood',2); pan(S,s*1.62,1.05,1.86,.7,.9,0,'w_four'); lamp(s*1.6,1.6,2.5,'upwin',.55)
    for i in range(15): a=-.5+i*4.14/15+PI*.75; 
    for i in range(16):
        a=PI*.62+i*PI*1.76/16
        S.rod((4.4*math.cos(a),0,4.4*math.sin(a)),(4.4*math.cos(a),.9,4.4*math.sin(a)),.045,'woodl',6)
        if i<15: b=PI*.62+(i+1)*PI*1.76/16; S.rod((4.4*math.cos(a),.9,4.4*math.sin(a)),(4.4*math.cos(b),.9,4.4*math.sin(b)),.05,'woodl',6); S.rod((4.4*math.cos(a),.45,4.4*math.sin(a)),(4.4*math.cos(b),.45,4.4*math.sin(b)),.03,'rope',5)
    lantern(S,1.1,0,3.6,.55,1.6); pot(S,-1.3,3.2,0,.34,'leaf_vine',1.4); pot(S,2.5,2.6,0,.3,'leaf_mix',1.3); [leaf(-2.2+k*.35,1.9+.5*math.sin(k),2.0,.5,'leaf_vine') for k in range(4)]
prefab('villa',villa,1024,.015,[['cyl',0,-.6,2.95,6]],[[0,0,4.1,4.1,0,0]])
def hut(S):      # open beach restaurant: round thatch on poles, bar and stools
    S.lathe((0,-.3,0),[(5,0),(5,.42),(0,.42)],'planks',22,2.); thatch(S,(0,0),5.6,3.0,3.6)
    for i in range(8): a=i*PI/4; col(S,4.3*math.cos(a),4.3*math.sin(a),.1,3.1,.14,'woodl',seg=8)
    S.lathe((0,.12,0),[(1.5,0),(1.5,1.05),(1.8,1.08),(1.8,1.18),(1.3,1.18),(1.3,0)],'planks',18,2.)
    for i in range(6): a=i*1.047+.5; S.lathe((2.5*math.cos(a),.12,2.5*math.sin(a)),[(.2,0),(.05,.05),(.05,.62),(.22,.66),(.22,.74),(0,.74)],'bluewood',10)
    for i in range(8): a=i*.785; S.lathe((1.5*math.cos(a),1.3,1.5*math.sin(a)),[(.07,0),(.09,.08),(0,.2)],['fruito','fruity','fruitr','fruitg'][i%4],8)
    lamp(0,2.6,0,'room',.55); lamp(3,2.5,3,'lantern',.55); lamp(-3,2.5,-3,'lantern',.56); [leaf(4.6*math.cos(a),.5,4.6*math.sin(a),.55,'leaf_mix') for a in(.4,1.2,2.8,3.6,5.1)]
prefab('beachhut',hut,1024,.015,[['cyl',0,0,1.9,1.2]],[[0,0,4.6,4.6,.12,.12]])
def light2(S):   # red and white lighthouse on a stone foot, with the keeper's house
    S.lathe((0,-3,0),[(4.6,0),(4.2,3.4),(0,3.4)],'greystone',18,3.)
    r=lambda y:2.5-1.05*y/16
    for k in range(6): a,b=k*16/6,(k+1)*16/6; S.lathe((0,.4,0),[(r(a),a),(r(b),b)],'redpaint' if k%2==0 else 'cream',24,3.)
    S.lathe((0,16.4,0),[(1.4,0),(2.3,.3),(2.3,.5),(0,.5)],'cream',24)
    for i in range(16): a=i*PI/8; b=(i+1)*PI/8; S.rod((2.2*math.cos(a),16.9,2.2*math.sin(a)),(2.2*math.cos(a),17.8,2.2*math.sin(a)),.04,'iron',5); S.rod((2.2*math.cos(a),17.8,2.2*math.sin(a)),(2.2*math.cos(b),17.8,2.2*math.sin(b)),.045,'iron',5)
    S.lathe((0,16.9,0),[(1.15,0),(1.15,1.9)],'lampglass',12); S.lathe((0,18.8,0),[(1.5,0),(1.1,.7),(.3,1.3),(.1,1.5),(.1,2.1),(0,2.2)],'redpaint',18); lamp(0,18,0,'beacon',.66)
    for i,(y,d) in enumerate(((3.4,0),(7,1),(10.6,0),(13.6,1))): win(S,0 if d==0 else r(y)-.05,y,r(y)-.05 if d==0 else 0,.7,1.1,d)
    pan(S,0,.4,2.5,1.1,2.1,0,'door_red',.03); S.box(-1,1,2.5,2.7,2.3,3.1,'whitewood'); S.box(4,8,-3,2.9,-2,2.2,'plaster'); gable(S,4,8,-2,2.2,2.9,4.6,'rooftile',.4,'plaster'); win(S,6,1,2.2,1.1,1.2,0,on=.56); pan(S,4.8,.1,2.2,.9,2.,0,'door_red')
prefab('lighthouse2',light2,1024,.015,[['cyl',0,0,2.7,19],['box',6,.1,2.1,2.2,4]],[[0,0,3.6,3.6,.4,.4]])
def dhoni(S):    # curved local sailing boat
    hull(S,0,0,0,1.9,'woodl'); tube(S,[(-3.4,.9,0),(-4.3,2.0,0),(-4.2,3.2,0)],[.16,.13,.05],'bluepaint',7); S.rod((.3,.3,0),(.3,7,0),.08,'woodd'); cloth(S,[(.3,1.6,.02),(3.6,1.7,.5),(.3,6.8,.02)],'cream'); cloth(S,[(.2,1.8,.02),(-2.9,1.5,.4),(.2,6.2,.02)],'redcloth')
prefab('dhoni',dhoni,0,0,[['box',0,0,3.0,1.2,1.5]])
def shed(S):     # Rafi's boat shed with nets
    for x in(-3,3):
        for z in(-2.5,2.5): S.box(x-.12,x+.12,-.5,3,z-.12,z+.12,'woodd',2)
    gable(S,-3.2,3.2,-2.7,2.7,3,4.9,'thatch',.6,None); S.box(-3.1,3.1,0,2.6,-2.6,-2.45,'greywood',2); hull(S,0,.25,.2,1.05,'bluewood')
    for i in range(5): cloth(S,[(3.02,2.7,-2+i*.9),(3.02,2.7,-1.1+i*.9),(3.15,.9+.2*(i%2),-1.2+i*.9),(3.1,1.2,-2+i*.9)],'netcloth')
    for i in range(6): S.lathe((3.2,2.5-.2*(i%3),-2+i*.8),[(0,0),(.14,.12),(.14,.2),(0,.3)],['fruitr','cream','fruito'][i%3],8)
    lantern(S,-2.6,2.3,2.4,.55)
prefab('boatshed',shed,512,.012,[['box',0,-2.5,3.2,.3,3],['box',0,.2,2.2,.7,1.4]])
def reef(k,cols):
    def f(S):
        q=random.Random(k)
        for i in range(9):
            a=q.uniform(0,6.28);r=q.uniform(0,1.3); x,z=r*math.cos(a),r*math.sin(a); m=cols[i%len(cols)]; t=i%3
            if t==0: [tube(S,[(x,-.4,z),(x+.25*math.cos(b),.4,z+.25*math.sin(b)),(x+.5*math.cos(b),.9+q.uniform(0,.6),z+.5*math.sin(b))],[.12,.09,.04],m,6) for b in(0,2.1,4.2)]
            elif t==1: rounded(S,(x,.1,z),.5,.42,.5,m,i,10,6,.1)
            else: S.lathe((x,-.3,z),[(.08,0),(.1,.4),(.55,.75),(.58,.8),(0,.62)],m,12)
    return f
prefab('reefA',reef(1,('coralp','coralo','coralv')),256,0); prefab('reefB',reef(2,('coralv','coraly','coralp')),256,0)
def bottle(S): S.lathe((0,0,0),[(0,0),(.1,.01),(.11,.05),(.11,.26),(.045,.34),(.04,.44),(.05,.45),(.05,.48),(0,.48)],'glowjar',12); S.lathe((0,.05,0),[(.045,0),(.045,.24)],'cream',8); S.lathe((0,.46,0),[(.04,0),(.035,.08),(0,.08)],'woodl',8)
prefab('bottle',bottle,0,0)
def wreck(S):    # the sunken pirate ship, seen from the front and side, broken and grown over
    n=16
    def sec(u): w=3.6*math.sin(PI*min(1,.18+.82*u)*.62+.1)**.9*(1 if u<.8 else 1-.5*(u-.8)/.2); return -11+22*u,w,.8*(2*u-1)**2*3
    for i in range(n):
        if i in(6,7): continue
        a,b=sec(i/n),sec((i+1)/n)
        for s in(-1,1):
            prof=[(0,0),(.55,.7),(.9,2.0),(1.0,3.4),(.95,4.6)]
            for (p,y),(q,z) in zip(prof,prof[1:]):
                F=[(a[0],y+a[2],s*p*a[1]),(b[0],y+b[2],s*p*b[1]),(b[0],z+b[2],s*q*b[1]),(a[0],z+a[2],s*q*a[1])]; S.face(F if s>0 else F[::-1],'darkwood',None,2); S.face([(x,yy,zz*.96) for x,yy,zz in (F[::-1] if s>0 else F)],'darkwood',None,2)
        S.face([(a[0],3.4+a[2],a[1]),(b[0],3.4+b[2],b[1]),(b[0],3.4+b[2],-b[1]),(a[0],3.4+a[2],-a[1])],'planks',None,2) if i not in(4,5,8) else None
    for x,h,t in((-5,9,.4),(3,7,-.5),(8,5,.3)): S.rod((x,2,0),(x+t*3,h+3,0),.26,'darkwood',9); S.rod((x+t*1.8-.0,h,-2.6),(x+t*1.8,h+.2,2.6),.12,'darkwood',7); cloth(S,[(x+t*1.8,h,-2.4),(x+t*1.8,h,2.2),(x+t*2.3-1,h-2.6,1.4),(x+t*2-.8,h-3.2,-1.9)],'sailrag')
    tube(S,[(-11,4.8,0),(-13.6,6.4,0),(-15.6,7.4,0)],[.3,.22,.08],'darkwood',8)
    for i in range(16): a=random.Random(i); x=a.uniform(-10,10); z=a.choice((-1,1))*a.uniform(2.4,3.4); rounded(S,(x,a.uniform(1.2,3.6),z),.5,.4,.4,['coralp','coralo','coralv','coraly'][i%4],i,8,5)
prefab('wreck',wreck,1024,0,[['box',-1,0,9,2.6,4]])
def searoom(S):
    room(S,60,44,26,'deepwall','seafloor','deepwall',8.)
prefab('room_sea',searoom,0,0,walls(60,44,26),[[0,0,30,22,0,0]])
def seaarch(S): arch(S,0,0,3.4,4.6,1.3,0,'mossstone',1.2,10); arch(S,0,0,3.4,4.6,1.5,0,'mossstone',.6,10); [rounded(S,(x,y,.6),.4,.3,.3,m,i,8,5) for i,(x,y,m) in enumerate(((-2.2,3.6,'coralp'),(1.9,5.0,'coralv'),(2.6,1.0,'coralo')))]
prefab('seaarch',seaarch,512,.03,[['box',-2.6,0,.9,.8,6],['box',2.6,0,.9,.8,6]])
finish('kit_maldives')
