from kitlib import *
def snowroof(S,x0,x1,z0,z1,y,ym,ov=.5): gable(S,x0,x1,z0,z1,y,ym,'slate',ov,None); gable(S,x0-.05,x1+.05,z0,z1,y+.16,ym+.2,'snowmat',ov+.05,None,.2)
def cabin(w,d,h,col,fl,stilt=0,turf=False):
    def f(S):
        S.box(-w/2,w/2,0,h,-d/2,d/2,col,2.2); S.box(-w/2-.1,w/2+.1,-.5 if not stilt else -.25,.12,-d/2-.1,d/2+.1,'greystone' if not stilt else 'greywood',2)
        for x in(-w/2,w/2):
            for z in(-d/2,d/2): S.box(x-.12,x+.12,0,h,z-.12,z+.12,'whitewood',2)
        for s in(-1,1): S.face([(s*w/2,h,s*d/2),(s*w/2,h,-s*d/2),(s*w/2,h+d*.42,0)],col,None,2.2)
        if turf: gable(S,-w/2,w/2,-d/2,d/2,h,h+d*.42,'turf',.6); [leaf(x,h+.4+(d/2-abs(z))*.84,z,.42,'pine') for x in np.arange(-w/2,w/2+.1,.9) for z in(-d/2*.7,0,d/2*.7)]
        else: snowroof(S,-w/2,w/2,-d/2,d/2,h,h+d*.42)
        grid(S,w,d,h,fl,max(3,int(w/1.9)),'w_four','whitewood',None,1.0,.9,1.1,True,(1,)); x=-w/2+w*1.5/max(3,int(w/1.9)); pan(S,x,.1,d/2,1.,2.,0,'door_red' if col!='redwood' else 'door_green'); bx(S,x,2.1,2.24,d/2,1.3,.14,0,'whitewood'); S.box(x-.8,x+.8,-.1,.1,d/2,d/2+1.1,'greywood')
        S.box(w*.22,w*.22+.7,h,h+d*.42+1.2,-.9,-.2,'greystone',2); S.box(w*.22-.08,w*.22+.78,h+d*.42+1.2,h+d*.42+1.42,-.98,-.12,'snowmat'); lantern(S,x+.95,1.5,d/2+.25,.52)
        if stilt:
            for x in np.linspace(-w/2+.2,w/2-.2,4):
                for z in(-d/2+.2,d/2+1.4): S.rod((x,-6,z),(x,0,z),.15,'woodd',7)
            S.box(-w/2-.6,w/2+.6,-.25,0,d/2,d/2+2.0,'greywood',2); [S.rod((x,0,d/2+1.9),(x,.9,d/2+1.9),.05,'whitewood',5) for x in np.linspace(-w/2-.5,w/2+.5,7)]; S.rod((-w/2-.5,.9,d/2+1.9),(w/2+.5,.9,d/2+1.9),.05,'whitewood',5)
    return f
for n,a in(('cabinA',(6.4,5,3.2,'redwood',1)),('cabinB',(7.6,5.4,5.2,'redwood',2)),('cabinC',(6,5,3.2,'yellowwood',1)),('cabinD',(6.8,5,5.0,'whitewood',2)),('cabinT',(6.6,5,2.8,'darkwood',1,0,True)),('cabinE',(6.2,5,3.4,'greenwood',1))): prefab(n,cabin(*a),768,.015,[['box',0,0,a[0]/2+.1,a[1]/2+.1,a[2]+2]])
prefab('boathouse',cabin(7,6,3.3,'redwood',1,1),768,.015,[['box',0,0,3.6,3.1,5]],[[0,4,4.1,1.1,0,0]])
def stave(S):    # tall wooden church with stacked roofs and dragon heads
    S.box(-4.6,4.6,-.5,.3,-5.6,5.6,'greystone'); 
    for (w,d,y,h,r) in((4.4,5.4,.3,2.6,1.5),(3.2,4.2,3.9,2.4,1.4),(2.0,2.4,7.0,2.2,1.2)): S.box(-w,w,y,y+h,-d,d,'darkwood',2); gable(S,-d,d,-w,w,y+h,y+h+r+.9,'slate',.7,'darkwood',.14,None,'z'); gable(S,-d,d,-w,w,y+h+.15,y+h+r+1.05,'snowmat',.62,None,.12,None,'z')
    S.box(-1.1,1.1,11,13.6,-1.1,1.1,'darkwood',2); S.lathe((0,13.6,0),[(1.9,0),(.7,1.5),(.12,5.4),(0,5.5)],'slate',4)
    for y,z in((6.0,6.4),(9.2,5.2)): tube(S,[(0,y-.4,z-.6),(0,y+.5,z+.1),(0,y+.9,z+.8),(0,y+.6,z+1.2)],[.16,.14,.13,.04],'darkwood',7)
    pan(S,0,.3,5.4,1.6,2.5,0,'door_red',.03); arch(S,0,5.5,1.7,2.6,.3,0,'darkwood',.35); [win(S,s*4.4,1.4,z,.7,1.1,1 if s>0 else 3,'w_diamond','darkwood',on=.55) for s in(-1,1) for z in(-3,0,3)]; [win(S,s*3.2,4.8,z,.6,.9,1 if s>0 else 3,'w_diamond','darkwood') for s in(-1,1) for z in(-2,2)]; lantern(S,1.6,.3,6.3,.5,1.7); lantern(S,-1.6,.3,6.3,.5,1.7)
prefab('stave',stave,1024,.02,[['box',0,0,4.6,5.6,14]])
def longship(S):
    n=14
    for i in range(n):
        f=lambda k:(-7+14*k/n,1.7*math.sin(PI*(k+.6)/(n+1.2))**.6,2.4*((2*k/n-1)**4)); a,b=f(i),f(i+1)
        for s in(-1,1):
            pr=[(0,-.3),(.6,.1),(.95,.8),(1.,1.4)]
            for (p,y),(q,z) in zip(pr,pr[1:]): F=[(a[0],y+a[2],s*p*a[1]),(b[0],y+b[2],s*p*b[1]),(b[0],z+b[2],s*q*b[1]),(a[0],z+a[2],s*q*a[1])]; S.face(F if s>0 else F[::-1],'planks',None,1.5); S.face([(x,yy,zz*.94) for x,yy,zz in(F[::-1] if s>0 else F)],'woodd',None,1.5)
        S.face([(a[0],.35+a[2],a[1]*.75),(b[0],.35+b[2],b[1]*.75),(b[0],.35+b[2],-b[1]*.75),(a[0],.35+a[2],-a[1]*.75)],'planks',None,1.5)
    tube(S,[(-6.7,2.6,0),(-7.6,4.4,0),(-7.4,5.6,0),(-8.4,5.9,0),(-8.9,5.5,0)],[.24,.2,.2,.18,.05],'woodd',8); tube(S,[(6.7,2.6,0),(7.6,4.2,0),(7.0,5.2,0),(6.5,4.7,0)],[.22,.18,.12,.04],'woodd',8)
    S.rod((0,.2,0),(0,7.6,0),.14,'woodd'); S.rod((0,7,-3.2),(0,7,3.2),.09,'woodd'); [cloth(S,[(.05+.25*math.sin(k*PI/6),2.2,-3+k),(.05+.25*math.sin((k+1)*PI/6),2.2,-2+k),(.05,6.9,-2+k),(.05,6.9,-3+k)],'redcloth' if k%2 else 'cream') for k in range(6)]
    [S.face([(-4+i*1.2+.42*math.cos(j*PI/5),1.35+.42*math.sin(j*PI/5),s*1.72) for j in range(10)][::s],['redcloth','gold','bluecloth'][i%3],None,1) for i in range(8) for s in(-1,1)]
prefab('longship',longship,512,0,[['box',0,0,6.6,1.8,2]])
def icef(k):
    def f(S):
        q=random.Random(k); 
        for i in range(6): a=q.uniform(0,6.28); r=q.uniform(0,.9); h=q.uniform(1.2,3.4)*(1.3 if i==0 else 1); S.lathe((r*math.cos(a),-.4,r*math.sin(a)),[(.42*h/2.4,0),(.5*h/2.4,h*.4),(.3*h/2.4,h*.8),(0,h)],'icemat',6,1.5)
    return f
prefab('iceA',icef(1),256,.02,[['cyl',0,0,1.1,2.6]]); prefab('iceB',icef(7),256,.02,[['cyl',0,0,1.1,2.6]])
def person_ice(S): S.lathe((0,-.1,0),[(.8,0),(.75,.3),(.6,1.0),(.55,1.7),(.3,2.2),(0,2.4)],'icemat',9,1.5); tube(S,[(0,.4,.35),(0,1.2,.42),(0,1.5,.4)],[.2,.24,.18],'bluecloth',8); rounded(S,(0,1.72,.34),.19,.21,.18,'cream',2,10,6,.02)
prefab('frozen',person_ice,256,.02,[['cyl',0,0,.7,2]])
def rack(S): 
    for x in(-2,0,2): S.rod((x-.6,0,0),(x,2.6,0),.06,'woodd',6); S.rod((x+.6,0,0),(x,2.6,0),.06,'woodd',6)
    for y in(1.7,2.5): S.rod((-2.2,y,0),(2.2,y,0),.05,'woodd',6); [S.face([(-2+i*.33,y,0),(-1.86+i*.33,y-.3,.02),(-2+i*.33,y-.62,0),(-2.14+i*.33,y-.3,-.02)][::s],'fishskin',None,1) for i in range(13) for s in(-1,1)]
prefab('fishrack',rack,256,0,[['box',0,0,2.4,.4,2.4]])
def snowman(S): [ball_(S,0,y,0,r) for y,r in((.45,.55),(1.2,.4),(1.75,.28))]; S.lathe((0,1.95,0),[(.32,0),(.32,.04),(.2,.05),(.2,.32),(0,.32)],'iron',12); S.lathe((0,1.42,0),[(.3,0),(.33,.08),(.28,.16)],'redcloth',12); S.rod((0,1.75,.25),(0,1.72,.55),.04,'fruito',6)
def ball_(S,x,y,z,r,m='snowmat'): S.lathe((x,y,z),[(0,-r)]+[(r*math.sin(i*PI/8),-r*math.cos(i*PI/8)) for i in range(1,8)]+[(0,r)],m,14)
prefab('snowman',snowman,256,0,[['cyl',0,0,.6,2]])
def sled(S): S.box(-.9,.9,.35,.45,-.35,.35,'planks',1); [tube(S,[(-1.0,.08,z),(.9,.08,z),(1.25,.3,z),(1.2,.55,z)],[.04]*4,'iron',5) for z in(-.3,.3)]; S.box(-.7,.2,.45,.95,-.3,.3,'redcloth',1)
prefab('sled',sled,256,0,[['box',0,0,1,.4,.9]])
def fall(S): [S.face([(-3+i*1.0,0,.3*math.sin(i*2)),(-2+i*1.0,0,.3*math.sin(i*2+2)),(-2+i*1.0,16,-1.5+.3*math.sin(i*2+2)),(-3+i*1.0,16,-1.5+.3*math.sin(i*2))],'icemat',None,3) for i in range(6)]; [S.lathe((-3+i*.6,15.5-q,-.6+.3*math.sin(i*2)),[(0,0),(.22,q*.6),(.3,q)],'icemat',6,2) for i,q in enumerate([5,9,4,12,7,14,6,10,13,5])]
prefab('icefall',fall,512,0)
def palace(S): # hall of ice behind the fall
    room(S,26,34,11,'icemat','icefloor','icemat',5.); [col(S,s*8,z,0,11,.8,'icemat',seg=8) for s in(-1,1) for z in(-12,-4,4,12)]
    [S.lathe((x,11-h,z),[(0,0),(.35,h*.6),(.5,h)],'icemat',6,2) for x,z,h in((-4,-8,3),(3,-3,2.4),(-2,5,3.5),(5,10,2),(0,-13,4))]; S.lathe((0,0,-12),[(3.4,0),(3.4,.3),(2.8,.3),(2.8,.6),(0,.6)],'icemat',12); [lamp(s*8,4,z,'cold',-1) for s in(-1,1) for z in(-10,0,10)]
prefab('room_ice',palace,1024,.02,walls(26,34,11)+[['cyl',s*8,z,.9,9] for s in(-1,1) for z in(-12,-4,4,12)],[[0,0,13,17,0,0],[0,-12,2.8,2.8,.6,.6]])
finish('kit_norway')
