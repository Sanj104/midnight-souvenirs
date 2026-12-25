from kitlib import *
def chest(S):
    S.box(-.5,.5,.05,.5,-.32,.32,'darkwood',1.); S.lathe((0,.5,0),[(.33,-.5),(.33,.5)],'darkwood',1) if 0 else None
    for i in range(6): a=i*PI/6; b=(i+1)*PI/6; S.face([(-.5,.5+.3*math.sin(a),.32*math.cos(a)),(.5,.5+.3*math.sin(a),.32*math.cos(a)),(.5,.5+.3*math.sin(b),.32*math.cos(b)),(-.5,.5+.3*math.sin(b),.32*math.cos(b))],'darkwood',None,1.)
    for s in(-1,1): S.face([(s*.5,.5+.3*math.sin(i*PI/6),-s*.32*math.cos(i*PI/6)) for i in range(7)][::1],'darkwood',None,1.)
    for x in(-.44,0,.44): S.box(x-.05,x+.05,.02,.54,-.35,.35,'gold',1); [S.box(x-.05,x+.05,.5+.3*math.sin(i*PI/6),.55+.31*math.sin(i*PI/6+.1),.31*math.cos(i*PI/6+.45),.36*math.cos(i*PI/6) if i<3 else .31*math.cos(i*PI/6),'gold',1) for i in range(0)]
    S.box(-.12,.12,.36,.6,.32,.4,'gold',1)
prefab('chest',chest,256,.01,[['box',0,0,.5,.32,.8]])
def tablet(S): S.lathe((0,-.3,0),[(1.1,0),(1.1,.4),(.85,.5),(0,.5)],'ruin',10,2); S.box(-.55,.55,.2,1.9,-.16,.16,'ruin',2); S.lathe((0,1.9,0),[(0,0)],'ruin') if 0 else None; S.face([(-.55,1.9,.16),(.55,1.9,.16),(.3,2.3,.16),(-.3,2.3,.16)],'ruin',None,2); S.face([(.55,1.9,-.16),(-.55,1.9,-.16),(-.3,2.3,-.16),(.3,2.3,-.16)],'ruin',None,2); S.face([(-.3,2.3,.16),(.3,2.3,.16),(.3,2.3,-.16),(-.3,2.3,-.16)],'ruin',None,2); S.face([(.55,1.9,.16),(.55,1.9,-.16),(.3,2.3,-.16),(.3,2.3,.16)],'ruin',None,2); S.face([(-.55,1.9,-.16),(-.55,1.9,.16),(-.3,2.3,.16),(-.3,2.3,-.16)],'ruin',None,2); [S.box(-.34+.02*(i%2),.34-.1*(i%3),.55+i*.24,.63+i*.24,.16,.19,'rune',1) for i in range(5)]; S.lathe((0,2.0,.17),[(.0,0)],'rune') if 0 else None
prefab('tablet',tablet,256,.03,[['cyl',0,0,.7,2]])
prefab('altar',lambda S:(S.lathe((0,-.4,0),[(.95,0),(.95,.55),(.6,.7),(.5,1.2),(.78,1.35),(.78,1.5),(0,1.5)],'ruin',10,2),[S.box(-.12+.6*math.cos(a)*0,.12,0,0,0,0,'ruin') for a in ()]),256,.02,[['cyl',0,0,.7,1.05]])
def brazier(S,fire=True):
    for k in range(3): a=k*2.094; S.rod((.38*math.cos(a),0,.38*math.sin(a)),(.12*math.cos(a+2.6),1.0,.12*math.sin(a+2.6)),.035,'iron',6)
    S.lathe((0,.92,0),[(.06,0),(.34,.1),(.46,.3),(.48,.34),(.4,.34),(.3,.2),(0,.16)],'copper',14)
prefab('brazier',brazier,256,0,[['cyl',0,0,.4,1.2]])
prefab('brazierlit',lambda S:(brazier(S),flame(S,0,1.1,0,1.1)),256,0,[['cyl',0,0,.4,1.2]])
def tent(S): 
    for s in(-1,1): S.face([(-1.6*s,0,1.5*s),(-1.6*s,0,-1.5*s),(0,1.9,-1.5*s),(0,1.9,1.5*s)][::-1],'canvas',None,2); S.face([(-1.55*s,0,1.5*s),(-1.55*s,0,-1.5*s),(0,1.85,-1.5*s),(0,1.85,1.5*s)],'canvas',None,2)
    S.face([(1.6,0,-1.5),(-1.6,0,-1.5),(0,1.9,-1.5)],'canvas',None,2); S.rod((0,0,1.5),(0,2.1,1.5),.04,'woodd'); 
prefab('tent',tent,256,0,[['box',0,-.2,1.2,1.2,1.7]])
def camp(S): [rounded(S,(.55*math.cos(i*.9),.05,.55*math.sin(i*.9)),.17,.13,.17,'rock',i,7,4) for i in range(7)]; [S.rod((.4*math.cos(i*1.6),.06,.4*math.sin(i*1.6)),(-.1*math.cos(i*1.6),.35,-.1*math.sin(i*1.6)),.06,'woodd',6) for i in range(4)]; flame(S,0,.12,0,.9)
prefab('camp',camp,256,0,[['cyl',0,0,.6,.5]])
prefab('crate',lambda S:(S.box(-.45,.45,0,.9,-.45,.45,'planks',1.),[S.box(a-.05,a+.05,-.01,.92,-.48,.48,'woodd',1) for a in(-.42,.42)]),256,.012,[['box',0,0,.46,.46,.9]],[[0,0,.46,.46,.9,.9]])
prefab('barrel',lambda S:(S.lathe((0,0,0),[(.3,0),(.38,.25),(.4,.5),(.38,.75),(.3,1.0),(.27,1.0),(.27,.95),(0,.95)],'planks',14,1),[S.lathe((0,y,0),[(r,0),(r,.06)],'iron',14) for y,r in((.14,.36),(.8,.375))]),256,0,[['cyl',0,0,.4,1]])
def portal(S):
    n=14
    for i in range(n+1): a=PI*i/n; r=2.1; S.lathe((0,0,0),[(0,0)],'ruin') if 0 else None; rounded(S,(-r*math.cos(a),1.9+r*math.sin(a),0),.4,.34,.42,'ruin',i+4,8,5)
    for s in(-1,1): [rounded(S,(s*2.1,.25+k*.55,0),.42,.36,.44,'ruin',k+30,8,5) for k in range(3)]
    S.face([(-1.8*math.cos(PI*i/12),max(0,1.9+1.8*math.sin(PI*i/12)),0) for i in range(13)][::-1]+[(-1.8,0,0),(1.8,0,0)],'portal',None,4)
prefab('portal',portal,256,0,[['cyl',-2.1,0,.5,3],['cyl',2.1,0,.5,3]])
def slab(S): S.lathe((0,-.35,0),[(1.0,0),(1.0,.42),(.86,.5),(0,.5)],'ruin',8,2); S.lathe((0,.155,0),[(.62,0),(.62,.012),(0,.012)],'rune',8)
prefab('slab',slab,256,.02)
prefab('signpost',lambda S:(S.rod((0,0,0),(0,2.2,0),.06,'woodd'),S.box(-.1,1.0,1.7,2.0,-.03,.05,'woodl',1),S.box(-1.0,.1,1.3,1.6,-.03,.05,'woodl',1)),256,.01)
prefab('nest',lambda S:(S.lathe((0,0,0),[(.5,0),(.62,.2),(.5,.3),(.35,.16),(0,.12)],'thatch',14,1),[rounded(S,(.14*math.cos(i*2.1),.24,.14*math.sin(i*2.1)),.1,.14,.1,'cream',i,8,6,.0) for i in range(3)]),256,0)
finish('kit_common')
