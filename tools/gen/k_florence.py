from kitlib import *
def casa(w,d,h,fl,col,shut,ar=False):
    def f(S):
        S.box(-w/2,w/2,-.4,h,-d/2,d/2,col,3); S.box(-w/2-.12,w/2+.12,h-.3,h,-d/2-.12,d/2+.12,'palestone',2); hip(S,-w/2,w/2,-d/2,d/2,h,h+1.9,'rooftile',.7); S.box(-w/2-.06,w/2+.06,h/fl+.1,h/fl+.3,-d/2-.06,d/2+.06,'palestone',2)
        for k in range(fl):
            y=k*h/fl+1.05; n=max(3,int(w/2))
            for i in range(n):
                x=-w/2+w*(i+.5)/n; ground=k==0
                if ground and ar: arch(S,x,d/2+.1,1.3,2.5,.3,0,'palestone',.25,8); pan(S,x,0,d/2,1.25,2.4,0,['door_green','win_cafe','door_red','win_book'][i%4])
                elif ground and i==n//2: arch(S,x,d/2+.1,1.2,2.5,.25,0,'palestone',.25,8); pan(S,x,0,d/2,1.15,2.4,0,'door_green')
                else: win(S,x,y,d/2,.85,1.45,0,'w_four','palestone',True,shut,.55+.01*((i+k)%4) if (i+k)%2 else None); k>0 and i%2==0 and [leaf(x-.3+j*.3,y-.02,d/2+.25,.26,'leaf_mix') for j in range(3)]
                win(S,x,y,-d/2,.85,1.4,2,'w_four','palestone',True,shut)
            [win(S,s*w/2,y,z,.85,1.4,1 if s>0 else 3,'w_four','palestone',True,shut) for s in(-1,1) for z in(-d/4,d/4)]
        lantern(S,1.1,2.0,d/2+.3,.5); pot(S,-w/2+.5,d/2+.6,0,.34,'leaf_mix',1.4); pot(S,w/2-.5,d/2+.6,0,.3,'leaf_vine',1.4)
        if shut=='greenwood': [leaf(-w/2+.4+.3*math.sin(k),.5+k*.42,d/2+.2,.5,'wisteria') for k in range(int(h/.45))]; [leaf(-w/2+.6+k*.45,h*.52+.2*math.sin(k*2),d/2+.2,.5,'wisteria') for k in range(int(w/.6))]
    return f
for n,a in(('casaA',(7,6,9,3,'ochre','greenwood')),('casaB',(8,6,6.4,2,'pinkplaster','bluewood',True)),('casaC',(6.4,6,9.4,3,'plaster','greenwood',True)),('casaD',(7.4,6,6.6,2,'ochre','woodd'))): prefab(n,casa(*a),768,.02,[['box',0,0,a[0]/2+.1,a[1]/2+.1,a[2]+2]])
def cathedral(S):   # our own ribbed-dome cathedral in striped marble
    for i in range(12): S.box(-9,9,i*1.3-(1 if i==0 else 0),(i+1)*1.3,-24,12,'marble' if i%3 else 'greenmarble',4)
    gable(S,-9,9,-24,12,15.6,20,'rooftile',.5,'marble',.2,None,'z') if 0 else gable(S,-12,24,-9,9,15.6,20,'rooftile',.4,'marble',.2,None,'z')
    S.lathe((0,12,-26),[(13,-13),(13,6),(12.2,6.4),(12.2,10),(12.6,10.4)],'marble',8,5.,PI/8); S.lathe((0,22.4,-26),[(12.6*math.cos(i*PI/16)**.9,13.5*math.sin(i*PI/16)) for i in range(8)]+[(1.6,13.4)],'rooftile',8,3.,PI/8)
    for k in range(8): a=PI/8+k*PI/4; tube(S,[(12.8*math.cos(i*PI/16)**.9*math.cos(a),22.5+13.6*math.sin(i*PI/16),-26-12.8*math.cos(i*PI/16)**.9*math.sin(a)) for i in range(8)],[.34]*8,'cream',6)
    S.lathe((0,35.6,-26),[(1.9,0),(1.6,.3),(1.6,3.4),(2,3.6),(0,6.2)],'cream',8); S.lathe((0,41.6,-26),[(0,0),(.5,.4),(.5,.8),(0,1.2)],'gold',10)
    for k in range(8): a=k*PI/4; S.lathe((12.3*math.cos(a)*.95,19.6,-26-12.3*math.sin(a)*.95),[(1.3,-.05),(1.3,.06)],'greenmarble',12) if 0 else None
    for x,w,h in((0,3,6.4),(-5.4,2,4.6),(5.4,2,4.6)): arch(S,x,12.2,w,h,.7,0,'marble',.8,12); pan(S,x,0,12.02,w,h*.97,0,'door_green')
    S.lathe((0,0,0),[(0,0)],'gold') if 0 else None; pts=[(2.2*math.cos(i*PI/12),12+2.2*math.sin(i*PI/12),12.08) for i in range(24)]; S.face(pts,'rosewin',[(.5+.5*math.cos(i*PI/12),.5+.5*math.sin(i*PI/12)) for i in range(24)]); tube(S,[(2.3*math.cos(i*PI/12),12+2.3*math.sin(i*PI/12),12.1) for i in range(25)],[.2]*25,'palestone',6); lamp(0,8,15,'window',.5)
    [win(S,s*9,6,z,1.4,5,1 if s>0 else 3,'rosewin','palestone',on=.55) for s in(-1,1) for z in(-14,-6,2)]
prefab('duomo',cathedral,2048,0,[['box',0,-6,9.2,18.2,24],['cyl',0,-26,13,30]])
def belltower(S):
    for i in range(18): S.box(-3,3,i*2-(1 if i==0 else 0),i*2+2,-3,3,'marble' if i%3 else 'pinkplaster',3)
    [S.box(-3.3,3.3,y,y+.5,-3.3,3.3,'palestone',2) for y in(8,16,24,35.6)]; [pan(S,DIR[d][0][0]*3,y,DIR[d][0][2]*3,1.5,4.6,d,'w_diamond') for d in range(4) for y in(10,18,27)]; hip(S,-3,3,-3,3,36,38.4,'rooftile',.6); lamp(0,31,4,'beacon',.6)
prefab('campanile',belltower,1024,.03,[['box',0,0,3.1,3.1,36]])
def oldbridge(S):  # covered bridge with little shops
    S.box(-36,36,3.2,4.0,-4,4,'palestone',3); 
    for x in(-24,0,24): arch(S,x,0,18,3.2-(-3)+-.6,8,0,'palestone',2.,14,0,3.,5.4) if 0 else None
    for x in(-36,-12,12,36): S.box(x-1.8,x+1.8,-8,3.2,-4.4,4.4,'palestone',3)
    for x0 in(-34.2,-10.2,13.8):
        pts=[(x0+10.2-10.2*math.cos(i*PI/12),-1.6+4.6*math.sin(i*PI/12)) for i in range(13)]
        for (a,b),(c,e) in zip(pts,pts[1:]):
            for z,fl in((4,0),(-4,1)): F=[(a,b,z),(c,e,z),(c,3.4,z),(a,3.4,z)]; S.face(F[::-1] if fl else F,'palestone',None,3)
            S.face([(a,b,4),(a,b,-4),(c,e,-4),(c,e,4)],'palestone',None,3)
    for i in range(12):
        x=-33+i*6
        if i in(5,6): continue
        for s in(-1,1): S.box(x-2.7,x+2.7,4,7.6,s*3.2-1.1,s*3.2+1.1,['ochre','pinkplaster','plaster'][(i+s)%3],3); gable(S,x-2.7,x+2.7,s*3.2-1.1,s*3.2+1.1,7.6,8.7,'rooftile',.35,'ochre'); [win(S,x+k*1.2,5.2,s*4.3,.8,1.1,0 if s>0 else 2,'w_four','woodd',True,'greenwood',.55) for k in(-1,1)]; pan(S,x,4,s*2.1,2.4,2.5,2 if s>0 else 0,['win_craft','win_cafe','win_book'][i%3])
    [lantern(S,x,4,s*3.2,.5,2.0) for x in(-2.6,2.6) for s in(-1,1)]; [S.box(-3,3,4,4.9,s*4-.15,s*4+.15,'palestone') for s in(-1,1)]; [stairs(S,-2.,2.,0,4,0,0,0,'palestone') for _ in ()]
prefab('oldbridge',oldbridge,2048,0,[['box',x,s*3.2,2.8,1.15,9] for x in(-33,-27,-21,-15,-9,9,15,21,27,33) for s in(-1,1)]+[['box',0,s*4,3.2,.2,5] for s in(-1,1)],[[0,0,36,4,4,4]])
def statue(S): S.box(-.8,.8,-.3,1.5,-.8,.8,'marble',2); S.box(-.95,.95,1.4,1.6,-.95,.95,'marble',2); [tube(S,[(s*.16,2.95,0),(s*.2+.06,2.3,.06*s),(s*.2,1.6,.0)],[.19,.13,.09],'marble',9) for s in(-1,1)]; rounded(S,(0,3.4,0),.33,.52,.24,'marble',1,12,8,.03); rounded(S,(.03,4.22,.03),.17,.22,.18,'marble',2,12,8,.02); tube(S,[(.33,3.72,0),(.62,3.3,.1),(.5,3.9,.3)],[.11,.09,.06],'marble',8); tube(S,[(-.33,3.72,0),(-.5,3.2,.06),(-.42,2.7,.1)],[.11,.09,.06],'marble',8); cloth(S,[(-.5,3.75,-.2),(.5,3.75,-.2),(.62,1.7,-.3),(-.62,1.7,-.34)],'marble')
prefab('statue',statue,512,.0,[['box',0,0,.9,.9,4]])
def easel(S): [S.rod((x,0,z),(0,2.0,0),.035,'woodl',6) for x,z in((-.5,.2),(.5,.2),(0,-.7))]; S.box(-.6,.6,.75,.82,.1,.24,'woodl',1); S.box(-.62,.62,.84,1.75,.12,.17,'woodd',1); pan(S,0,.88,.17,1.16,.83,0,'paintC')
prefab('easel',easel,256,.0,[['cyl',0,0,.5,1.6]])
def bigframe(S): [S.box(*q,-.35,.35,'gold',1.5) for q in((-3.2,-2.4,-.3,7),(2.4,3.2,-.3,7),(-3.2,3.2,6.2,7),(-3.2,3.2,-.4,.25))]; [rounded(S,(x,y,.3),.5,.5,.25,'gold',i,10,6,.1) for i,(x,y) in enumerate(((-2.8,6.6),(2.8,6.6),(-2.8,.2),(2.8,.2),(0,6.8)))]; pan(S,0,.25,0,4.8,5.95,0,'portal'); pan(S,0,.25,-.1,4.8,5.95,2,'paintB'); lamp(0,3,2,'violet',.6)
prefab('bigframe',bigframe,512,.02,[['box',-2.8,0,.5,.4,6],['box',2.8,0,.5,.4,6],['box',0,-.2,2.6,.2,6]])
def gallery(S):
    room(S,20,34,9,'redwall','checker','plaster',4.); [S.box(-10,10,y,y+.35,-17+.0,-16.8,'gold') for y in(8.4,1.0)]
    for s in(-1,1):
        for i in range(5): z=-13+i*6.4; d=3 if s>0 else 1; [bx(S,s*10,2.4+o,2.4+o+t,z,3.4,.14,d,'gold') for o,t in((0,.2),(2.5,.2))]; pan(S,s*10,2.55,z,3.2,2.4,d,['paintA','paintB','paintC'][(i+(s>0))%3],.1); lamp(s*8,5.6,z,'window',-1)
    for x,z in((-6,-9),(6,-9),(-6,2),(6,2)): S.box(x-.5,x+.5,0,1.3,z-.5,z+.5,'marble',2); rounded(S,(x,1.75,z),.42,.42,.3,'marble',1,12,8,.03); rounded(S,(x,2.45,z),.26,.34,.28,'marble',2,12,8,.02)
    S.box(-2.4,2.4,0,.5,-15,-11,'marble',2); [S.rod((-1.6+i*.9,8.9,3),(-1.6+i*.9,8.4,3),.02,'gold') for i in range(4)]
prefab('room_gallery',gallery,1024,0,walls(20,34,9)+[['box',x,z,.6,.6,2] for x,z in((-6,-9),(6,-9),(-6,2),(6,2))],[[0,0,10,17,0,0],[0,-13,2.4,2,.5,.5]])
prefab('gondola',lambda S:(hull(S,0,0,0,1.5,'darkwood'),S.box(-.7,.7,.4,.7,-.5,.5,'redcloth',1)),0,0,[['box',0,0,2.3,.8,1]])
finish('kit_florence')
