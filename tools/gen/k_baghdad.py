from kitlib import *
def cityhouse(w,d,h,fl,col,shut,aw,dm):
    def f(S):
        S.box(-w/2,w/2,-.4,h,-d/2,d/2,col,3); S.box(-w/2-.1,w/2+.1,h-.35,h-.1,-d/2-.1,d/2+.1,'palestone',2)
        for i in range(int(w/.7)): x=-w/2+.1+i*.7; S.face([(x,h,d/2),(x+.5,h,d/2),(x+.5,h+.4,d/2),(x+.25,h+.7,d/2),(x,h+.4,d/2)],col); S.face([(x,h,d/2),(x+.5,h,d/2),(x+.5,h+.4,d/2),(x+.25,h+.7,d/2),(x,h+.4,d/2)][::-1],col)
        [S.box(a,b,h,h+.4,c,e,col,3) for a,b,c,e in((-w/2,w/2,-d/2,-d/2+.2),(-w/2,-w/2+.2,-d/2,d/2),(w/2-.2,w/2,-d/2,d/2))]
        for k in range(fl):
            y=k*h/fl+1.1
            for i in range(3):
                x=-w/2+w*(i+.5)/3
                if not(k==0 and i==1): win(S,x,y,d/2,.8,1.25,0,'w_star','woodd',True,shut,.55+.01*i); S.lathe((0,0,0),[(0,0)],'gold') if 0 else None
                win(S,x,y,-d/2,.8,1.2,2,'w_star','woodd')
            [win(S,s*w/2,y,0,.8,1.2,1 if s>0 else 3,'w_star','woodd') for s in(-1,1)]
        arch(S,0,d/2+.12,1.3,2.5,.26,0,'bluetile',.4,8,1,1.4); pan(S,0,0,d/2,1.25,2.4,0,'door_blue')
        if fl>1: S.box(-1.3,1.3,h/2+.35,h/2+.5,d/2,d/2+1.1,'woodd',1); [S.rod((-1.25+i*.25,h/2+.5,d/2+1.05),(-1.25+i*.25,h/2+1.35,d/2+1.05),.03,'woodl',5) for i in range(11)]; S.box(-1.3,1.3,h/2+1.35,h/2+1.45,d/2+1.,d/2+1.1,'woodd',1); [leaf(-1.2+k*.4,h/2+1.2,d/2+1.1,.36,'leaf_vine') for k in range(6)]
        if aw: cloth(S,[(-w/2+.1,2.95,d/2+.3),(w/2-.1,2.95,d/2+.3),(w/2-.1,2.45,d/2+2.1),(-w/2+.1,2.45,d/2+2.1)][::-1],aw); [S.rod((s*(w/2-.15),0,d/2+2.05),(s*(w/2-.15),2.45,d/2+2.05),.05,'woodd',5) for s in(-1,1)]; S.box(-w/2+.3,-.9,0,.8,d/2+.4,d/2+1.4,'woodl',1); [S.lathe((-w/2+.6+k*.42,.8,d/2+.8),[(.18,0),(0,.32)],['fruito','fruitr','fruity','greencloth'][k%4],9) for k in range(int((w/2-1.2)/.42))]
        if dm: onion(S,(w*.1,h+.1,-.4),1.5,dm,16)
        lantern(S,1.0,1.7,d/2+.35,.5); lantern(S,-1.0,1.7,d/2+.35,.51); pot(S,w/2-.5,d/2+.6,0,.32,'leaf_vine',1.3); S.box(w*.18,w*.18+1.0,h+.02,h+.06,-1.6,-.4,'carpetB',1)
    return f
for n,a in(('souqA',(6.4,5.6,6.4,2,'mudplaster','bluewood','redcloth',None)),('souqB',(6,5.4,3.8,1,'plaster','greenwood','purplecloth','bluetile')),('souqC',(7,5.8,6.8,2,'pinkplaster','bluewood','bluecloth',None)),('souqD',(5.6,5.2,6.2,2,'plaster','bluewood',None,'goldtile'))): prefab(n,cityhouse(*a),768,.02,[['box',0,0,a[0]/2+.1,a[1]/2+.1,a[2]+1]])
def palaceB(S):
    S.box(-22,22,-1,1.2,-14,8,'palestone',4); stairs(S,-5,5,0,1.2,12,8,5,'palestone'); S.box(-20,20,1.2,10,-13,3,'plaster',5); S.box(-20.4,20.4,9.6,10.4,-13.4,3.4,'bluetile',4)
    for i in range(8): x=-17.5+i*5; arch(S,x,3.6,3.2,6,.7,0,'plaster',.9,10,1,4); pan(S,x,1.2,3.02,3.0,5.4,0,'bluetile',.02,[(0,0),(1.6,0),(1.6,3),(0,3)]) if i not in(3,4) else pan(S,x,1.2,3.02,3.0,5.2,0,'door_blue'); lamp(x,4.4,5,'lantern',.5+.01*i)
    onion(S,(0,10.2,-5),7.2,'goldtile',28,1.25); S.lathe((0,9.6,-5),[(7.4,0),(7.0,1.6),(6.4,1.8)],'bluetile',28); [onion(S,(s*13,10.2,-5),3.6,'goldtile',20) for s in(-1,1)]; [S.lathe((s*13,9.6,-5),[(3.6,0),(3.3,1.2)],'bluetile',20) for s in(-1,1)]
    for s in(-1,1):
        for z in(5,-13): S.lathe((s*20,0,z),[(1.7,0),(1.4,8),(1.2,17),(1.8,17.8),(1.8,18.4),(1.0,18.5),(.95,21.6),(1.2,21.8)],'palestone',16,3.); S.lathe((s*20,12,z),[(1.42,0),(1.38,1.2)],'bluetile',16); onion(S,(s*20,21.8,z),1.25,'goldtile',14); lamp(s*20,20,z,'lantern',.55)
    [pot(S,x,9,1.2-1.2,.5,'leaf_vine',1.4) for x in(-7,7)]
prefab('palaceB',palaceB,2048,.0,[['box',0,-5,20.2,8.2,20],['cyl',-20,5,1.7,20],['cyl',20,5,1.7,20]],[[0,-3,22,11,1.2,1.2],[0,10,5,2,0,1.2]])
def minaret(S): S.box(-2,2,-.5,4,-2,2,'mudbrick',3); S.lathe((0,4,0),[(1.7,0),(1.4,10),(2.1,11),(2.1,11.7),(1.3,11.8),(1.2,15)],'mudbrick',16,3.); [S.lathe((0,y,0),[(1.75-.03*y+.12,0),(1.75-.03*y+.1,.9)],'bluetile',16) for y in(5.4,9)]; onion(S,(0,19,0),1.5,'bluetile',16); lamp(0,16.6,0,'beacon',.6)
prefab('minaret',minaret,768,.02,[['box',0,0,2.1,2.1,16]])
def tilegate(S): arch(S,0,0,4.6,6.4,2.2,0,'bluetile',2.0,12,1,2.4); S.box(-4.9,4.9,8.2,9.0,-1.4,1.4,'palestone',3); [onion(S,(s*3.9,9,0),1.0,'bluetile',12) for s in(-1,1)]; [lantern(S,s*3.2,2.6,1.4,.5) for s in(-1,1)]; [leaf(-4.4+k*.5,7.4-abs(k-1)*.3,1.3,.6,'leaf_vine') for k in range(7)]
prefab('tilegate',tilegate,768,.02,[['box',-3.4,0,1.1,1.2,8],['box',3.4,0,1.1,1.2,8]])
def lampstall(S):
    [S.rod((x,0,z),(x,2.7,z),.06,'woodd',6) for x in(-1.9,1.9) for z in(-.9,.9)]; cloth(S,[(-2.1,2.8,-1.1),(2.1,2.8,-1.1),(2.1,2.5,1.5),(-2.1,2.5,1.5)][::-1],'purplecloth'); S.box(-1.8,1.8,.0,.9,-.6,.4,'woodd',1); S.box(-1.9,1.9,.9,.98,-.7,.5,'carpetR',1)
    for i in range(9): x=-1.7+i*.42; y=2.1-.35*(i%3); S.lathe((x,y,.9),[(.02,-.2),(.14,-.05),(.16,.08),(.06,.24),(.02,.5)],['glowlantern','glowteal','glowcoral','glowviolet'][i%4],9)
    lamp(0,1.9,1.2,'lantern',.46); lamp(-1.6,1.9,1.2,'violet',.47); [S.lathe((-1.5+i*.6,.98,-.1),[(.08,0),(.16,.08),(.05,.2),(0,.24)],'gold',9) for i in range(6)]
prefab('lampstall',lampstall,256,0,[['box',0,-.1,1.9,.7,1.4]])
def rugstall(S): [S.rod((s*2,0,0),(s*2,2.6,0),.07,'woodd',6) for s in(-1,1)]; S.rod((-2.1,2.5,0),(2.1,2.5,0),.05,'woodd',6); [cloth(S,[(-1.9+i*1.3,.3,.04),(-.75+i*1.3,.3,.04),(-.75+i*1.3,2.5,.04),(-1.9+i*1.3,2.5,.04)],['carpetR','carpetB','carpetR'][i]) for i in range(3)]; [S.lathe((-1.4+i*.9,.18,.9),[(.18,-.6),(.18,.6)],'carpetB',10) if 0 else S.rod((-1.6+i*.9,.18,.9),(-1.0+i*.9,.18,1.1),.18,['carpetB','carpetR'][i%2],9) for i in range(4)]
prefab('rugstall',rugstall,256,0,[['box',0,0,2.1,.3,2.6]])
def fount(S): S.lathe((0,-.2,0),[(3.4,0),(3.4,.8),(3.6,.85),(3.6,1.0),(3.1,1.0),(3.0,.6),(0,.6)],'bluetile',8,1.5); S.lathe((0,.72,0),[(0,0)][:0]+[(3.05,0),(0,.0)],'water',16); S.lathe((0,.4,0),[(.6,0),(.3,.4),(.24,1.3),(1.1,1.7),(1.2,1.85),(.9,1.85),(.2,1.75),(.15,2.4),(.5,2.6),(0,2.75)],'marble',16)
prefab('fountainB',fount,512,0,[['cyl',0,0,3.6,1.1]])
def dow(S): hull(S,0,0,0,1.6,'woodl'); S.box(-1.6,1.6,1.9,2.0,-.9,.9,'redcloth',1); [S.rod((x,.4,z),(x,1.95,z),.04,'woodd',5) for x in(-1.5,1.5) for z in(-.8,.8)]; lantern(S,1.8,1.2,0,.5)
prefab('riverboat',dow,0,0,[['box',0,0,2.4,1.,1.5]])
def vault(S):
    room(S,24,28,9,'bluetile','carpetR','darkstone',3.); [arch(S,x,-13.4,3.4,6,.6,0,'goldtile',.7,10,1,2) for x in(-7,0,7)]; [col(S,s*8,z,0,9,.55,'marble') for s in(-1,1) for z in(-7,0,7)]; q=random.Random(2)
    for i in range(12): x,z=q.uniform(-9,9),q.uniform(-11,-4); rounded(S,(x,.1,z),q.uniform(.6,1.3),q.uniform(.3,.7),q.uniform(.6,1.2),'goldpile',i,10,6,.06); 
    for i in range(16): x,y,z=q.uniform(-9,9),q.uniform(3.4,6.5),q.uniform(-10,10); S.lathe((x,y,z),[(.03,-.3),(.24,-.1),(.26,.12),(.1,.36),(.02,9-y)],['glowlantern','glowteal','glowviolet','glowcoral'][i%4],9); i%3==0 and lamp(x,y-.4,z,['lantern','cold','violet'][i%3],-1)
    S.lathe((0,0,-9),[(1.4,0),(1.2,.3),(.8,1.0),(0,1.0)],'marble',12); lamp(0,3,-8,'violet',-1)
prefab('room_vault',vault,1024,0,walls(24,28,9)+[['cyl',s*8,z,.7,9] for s in(-1,1) for z in(-7,0,7)],[[0,0,12,14,0,0]])
finish('kit_baghdad')
