from kitlib import *
def terrace(w,d,h,fl,wall,shop,bay):
    def f(S):
        S.box(-w/2,w/2,-.4,h,-d/2,d/2,wall,2.6); S.box(-w/2-.1,w/2+.1,h-.35,h,-d/2-.1,d/2+.15,'cream',2); gable(S,-w/2,w/2,-d/2,d/2,h,h+2.4,'slate',.25,wall); [S.box(s*(w/2-.6)-.45,s*(w/2-.6)+.45,h+.4,h+3.4,-.5,.5,wall,2) for s in(-1,1)]; [S.lathe((s*(w/2-.6)+k*.25,h+3.4,0),[(.1,0),(.08,.5)],'terracotta',8) for s in(-1,1) for k in(-1,0,1)]; [S.face(p,'cream') for p in ()]
        for k in range(fl):
            y=k*h/fl+1.1
            for i in range(3):
                x=-w/2+w*(i+.5)/3
                if k==0 and shop: continue
                if k==0 and i==1: continue
                win(S,x,y,d/2,.95,1.6,0,'w_four','cream',True,None,.5+.012*((i+k*2)%5) if (i+k)%2==0 else None)
            [win(S,-w/2+w*(i+.5)/3,y,-d/2,.95,1.5,2,'w_four','cream') for i in range(3)]; [win(S,s*w/2,y,0,.9,1.5,1 if s>0 else 3,'w_four','cream') for s in(-1,1)]
        if shop: S.box(-w/2,w/2,0,.6,d/2,d/2+.25,shop[0],2); S.box(-w/2,w/2,2.7,3.4,d/2,d/2+.35,shop[0],2); pan(S,0,2.78,d/2+.35,w*.8,.55,0,shop[2]); [pan(S,x,.6,d/2+.1,w*.36,2.05,0,shop[1]) for x in(-w*.29,w*.29)]; pan(S,0,0,d/2+.12,1.1,2.4,0,'door_green'); [S.box(x-.08,x+.08,.6,2.7,d/2,d/2+.25,shop[0],1) for x in(-w/2+.08,-w*.1,w*.1,w/2-.08)]; lamp(-w*.28,1.6,d/2+1,'window',.48); lamp(w*.28,1.6,d/2+1,'window',.49)
        else: S.box(-.9,.9,0,.4,d/2,d/2+1.0,'cream',1); pan(S,0,.4,d/2,1.1,2.2,0,'door_red' if w<6.5 else 'door_blue'); [col(S,s*.85,d/2+.85,.4,2.4,.11,'cream',seg=10) for s in(-1,1)]; S.box(-1.1,1.1,2.8,3.05,d/2,d/2+1.1,'cream',1); [S.rod((x,0,d/2+1.3),(x,1.0,d/2+1.3),.03,'iron',5) for x in np.arange(-w/2+.2,w/2,.3) if abs(x)>.9]; [S.rod((a,.95,d/2+1.3),(b,.95,d/2+1.3),.03,'iron',5) for a,b in((-w/2+.2,-.95),(.95,w/2-.2))]
        lantern(S,1.15,1.9,d/2+.35,.46)
    return f
SH=[('greenwood','win_book','sign_book'),('bluewood','win_cafe','sign_cafe'),('redwood','win_craft','sign_craft'),('darkwood','win_lamp','sign_lamp')]
for n,a in(('terrA',(6.4,7,9.4,3,'brick',None,0)),('terrB',(6.8,7,9.6,3,'plaster',None,0)),('terrC',(6.6,7,9.2,3,'brick',SH[0],0)),('terrD',(6.6,7,9.4,3,'ochre',SH[2],0)),('terrE',(7.2,7,6.6,2,'brick',SH[1],0))): prefab(n,terrace(*a),768,.015,[['box',0,0,a[0]/2+.1,a[1]/2+.3,a[2]+3]])
def gothic(S,x0,x1,z0,z1,h,mat='palestone'):
    S.box(x0,x1,-1,h,z0,z1,mat,3); n=int((x1-x0)/3)
    for i in range(n+1): x=x0+(x1-x0)*i/n; [S.box(x-.3,x+.3,-1,h+1.0,z-.25,z+.25,mat,2) for z in(z0,z1)]; [S.lathe((x,h+1.0,z),[(.4,0),(.08,1.6),(0,1.7)],mat,4,1,PI/4) for z in(z0,z1)]
    for i in range(n):
        x=x0+(x1-x0)*(i+.5)/n
        for y in np.arange(1.2,h-2.4,3.4): [win(S,x,y,z,1.5,2.4,d,'w_diamond','palestone',True,None,.5+.01*((i*3)%6) if d==0 and i%2==0 else None) for z,d in((z1,0),(z0,2))]
def parliament(S): gothic(S,-26,26,-7,7,11); gable(S,-26,26,-6,6,11,14,'slate',.1,'palestone'); [gothic(S,x-3.4,x+3.4,-7.6,7.6,16) for x in(-26,0)]; [S.lathe((x+s*2.8,16,z),[(.9,0),(.8,2),(.1,5),(0,5.2)],'slate',8) for x in(-26,0) for s in(-1,1) for z in(-6.4,6.4)]
prefab('parliament',parliament,2048,0,[['box',0,0,30,7.8,16]])
def clocktower(S):
    S.box(-4,4,-1,26,-4,4,'palestone',3); [S.box(sx*4-.5,sx*4+.5,-1,27,sz*4-.5,sz*4+.5,'palestone',2) for sx in(-1,1) for sz in(-1,1)]; [win(S,DIR[d][0][0]*4+DIR[d][1][0]*k,y,DIR[d][0][2]*4+DIR[d][1][2]*k,.9,3.4,d,'w_diamond','palestone',False) for d in range(4) for k in(-1.7,0,1.7) for y in(3,8,13,18)]
    S.box(-4.7,4.7,26,34.6,-4.7,4.7,'palestone',3); S.box(-5,5,25.6,26.2,-5,5,'gold',2); S.box(-5,5,34.4,35.0,-5,5,'gold',2); [pan(S,DIR[d][0][0]*4.7,26.6,DIR[d][0][2]*4.7,7.4,7.4,d,'clockface',.06) for d in range(4)]; S.box(-3.8,3.8,35,38.6,-3.8,3.8,'palestone',2); [arch(S,DIR[d][0][0]*3.9+DIR[d][1][0]*k,DIR[d][0][2]*3.9+DIR[d][1][2]*k,1.3,2.9,.2,d,'gold',.3,8,1) if 0 else pan(S,DIR[d][0][0]*3.8+DIR[d][1][0]*k,35.2,DIR[d][0][2]*3.8+DIR[d][1][2]*k,1.4,3,d,'w_diamond') for d in range(4) for k in(-2,0,2)]
    hip(S,-4,4,-4,4,38.6,44,'slate',.5,.1); S.lathe((0,43,0),[(1.4,0),(1.2,2.2),(.2,7),(0,8)],'slate',4,2,PI/4); S.lathe((0,50.6,0),[(.05,0),(.35,.4),(.05,.9),(0,2)],'gold',8); lamp(0,30,7,'beacon',.55); pan(S,0,0,4,2,3.2,0,'door_green',.04); [S.lathe((sx*4.6,35,sz*4.6),[(.5,0),(.1,2.6),(0,2.7)],'gold',4,1,PI/4) for sx in(-1,1) for sz in(-1,1)]
prefab('clocktower',clocktower,1024,0,[['box',0,0,4.5,4.5,40]])
def gbridge(S):   # green iron bridge with stone piers, 72 m
    S.box(-36,36,3.0,3.8,-4.4,4.4,'greystone',3)
    for x in(-36,-12,12,36): S.box(x-1.5,x+1.5,-9,3.8,-5,5,'greystone',3); S.lathe((x,3.8,4.8),[(.5,0),(.4,1.2),(0,1.4)],'greystone',8); S.lathe((x,3.8,-4.8),[(.5,0),(.4,1.2),(0,1.4)],'greystone',8); [lantern(S,x,5.0,s*4.8,.46,2.2) for s in(-1,1)]
    for x0 in(-34.5,-10.5,13.5):
        for s in(-1,1):
            pts=[(x0+i*21/12,-1.6+4.4*math.sin(i*PI/12)) for i in range(13)]
            for (a,b),(c,e) in zip(pts,pts[1:]): F=[(a,b,s*4.4),(c,e,s*4.4),(c,e+.5,s*4.4),(a,b+.5,s*4.4)]; S.face(F[::s],'greeniron',None,2); S.rod((a,b+.4,s*4.4),(a,3.2,s*4.4),.09,'greeniron',5)
    [S.box(-36,36,4.7,4.85,s*4.3-.08,s*4.3+.08,'greeniron',2) for s in(-1,1)]; [S.rod((x,3.8,s*4.3),(x,4.75,s*4.3),.045,'greeniron',5) for x in np.arange(-35.6,36,.8) for s in(-1,1)]
prefab('gbridge',gbridge,1024,0,[['box',0,s*4.4,36,.2,5] for s in(-1,1)],[[0,0,36,4.4,3.8,3.8]])
def wheel(S):
    R=17; [S.rod((x,-1,z),(0,R+3,z*.25),.4,'whitewood',8) for x in(-8,8) for z in(-3.4,3.4)]; [tube(S,[(R*math.cos(a),R+3+R*math.sin(a),z) for a in [i*PI/18 for i in range(37)]],[.16]*37,'whitewood',6) for z in(-.7,.7)]; [S.rod((0,R+3,0),(R*math.cos(a),R+3+R*math.sin(a),0),.05,'steel',4) for a in [i*PI/10 for i in range(20)]]; S.rod((0,R+3,-1.2),(0,R+3,1.2),.9,'whitewood',12); [rounded(S,((R+1.3)*math.cos(a),R+3+(R+1.3)*math.sin(a),0),.8,.8,1.2,'glowcabin',1,9,6,.0) for a in [i*PI/10 for i in range(20)]]; lamp(0,6,4,'violet',.5)
prefab('bigwheel',wheel,0,0,[['cyl',-8,3.4,.6,6],['cyl',8,3.4,.6,6],['cyl',-8,-3.4,.6,6],['cyl',8,-3.4,.6,6]])
def bus(S):
    S.box(-4.2,4.2,.45,4.3,-1.25,1.25,'buspaint',2.5); S.box(-4.25,4.25,2.3,2.5,-1.28,1.28,'cream',2); [pan(S,-3.4+i*1.36,y,s*1.25,1.15,.95,0 if s>0 else 2,'w_four',.03) for i in range(6) for y in(1.25,2.95) for s in(-1,1)]; [pan(S,s*4.2,y,0,2.1,1.0,1 if s>0 else 3,'w_four',.03) for s in(-1,1) for y in(1.3,2.9)]; S.lathe((0,4.3,0),[(0,0)],'buspaint') if 0 else S.box(-4,4,4.3,4.45,-1.1,1.1,'cream',2); [S.lathe((x,.5,z),[(0,0)],'iron') if 0 else tube(S,[(x+.36*math.cos(a),.48+.36*math.sin(a),z) for a in [i*PI/6 for i in range(13)]],[.16]*13,'iron',6) for x in(-2.7,2.7) for z in(-1.15,1.15)]; [S.lathe((-4.25,.9,z),[(0,-.12),(.14,0),(0,.12)],'lampglass',8) for z in(-.8,.8)]
prefab('bus',bus,512,.03,[['box',0,0,4.3,1.35,4.4]])
def booth(S): S.box(-.5,.5,0,.25,-.5,.5,'redpaint',1); [S.box(sx*.46-.05,sx*.46+.05,.2,2.4,sz*.46-.05,sz*.46+.05,'redpaint',1) for sx in(-1,1) for sz in(-1,1)]; [pan(S,DIR[d][0][0]*.44,.3,DIR[d][0][2]*.44,.84,1.9,d,'w_grid',.01) for d in range(4)]; S.box(-.55,.55,2.35,2.65,-.55,.55,'redpaint',1); S.lathe((0,2.65,0),[(.7,0),(.4,.2),(0,.26)],'redpaint',4,1,PI/4); lamp(0,1.6,1,'window',.46)
prefab('phonebox',booth,256,.015,[['box',0,0,.55,.55,2.6]])
def barge(S): S.box(-7,7,-.4,1.0,-1.6,1.6,'bluepaint',2); S.box(-5,5,1.0,2.6,-1.3,1.3,'whitewood',2); [win(S,-4+i*1.6,1.35,s*1.3,1.1,.8,0 if s>0 else 2,'w_four','bluewood',False,None,.5 if i%2 else None) for i in range(6) for s in(-1,1)]; S.box(-5.3,5.3,2.6,2.75,-1.5,1.5,'redwood',2); S.lathe((3.6,2.7,0),[(.3,0),(.28,1.2)],'redpaint',10)
prefab('barge',barge,256,0,[['box',0,0,7,1.6,2.8]])
def gears(S):
    room(S,24,30,14,'brick','floor','darkwood',4.)
    def gear(x,y,z,r,m,d): 
        n=int(r*7); p=lambda a,k,o:(x+k*math.cos(a),y+k*math.sin(a),z+o) if d==0 else (x+o,y+k*math.sin(a),z-k*math.cos(a))
        P=[]; [P.extend([(i*2*PI/n,r*1.12),((i+.5)*2*PI/n,r*1.12),((i+.5)*2*PI/n,r),((i+1)*2*PI/n,r)]) for i in range(n)]
        for (a,k),(b,l) in zip(P,P[1:]+P[:1]): S.face([p(a,k,.2),p(b,l,.2),p(b,r*.72,.2),p(a,r*.72,.2)][::-1] if 0 else [p(a,r*.72,.2),p(a,k,.2),p(b,l,.2),p(b,r*.72,.2)],m,None,2); S.face([p(a,k,-.2),p(b,l,-.2),p(b,l,.2),p(a,k,.2)],m,None,2)
        for i in range(6): a=i*PI/3; q0,q1=p(a,0,.05),p(a,r*.76,.05); S.rod(q0,q1,.16,m,6)
        S.rod(p(0,0,-.5),p(0,0,.6),r*.2,'iron',10)
    gear(-6,6,-14.2,4.4,'gold',0); gear(2.4,8.4,-14.0,3.4,'copper',0); gear(8.2,4.6,-14.2,2.6,'gold',0); gear(3,3.2,-13.8,1.7,'steel',0); gear(-11.4,6,2,3.8,'copper',1); gear(-11.2,8,-5.4,2.8,'gold',1); S.lathe((0,14,0),[(.05,-8),(.05,0)],'gold',6); S.lathe((0,5.4,0),[(0,-.7),(.7,0),(0,.7)],'gold',14); [lamp(x,4,z,'lantern',-1) for x,z in((-9,-9),(9,-9),(-9,9),(9,9))]; pan(S,11.9,3,0,8,8,3,'clockface',.05)
prefab('room_gears',gears,512,0,walls(24,30,14),[[0,0,12,15,0,0]])
finish('kit_london')
