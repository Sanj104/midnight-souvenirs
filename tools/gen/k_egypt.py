from kitlib import *
def pyr(b,h,n,mat):
    def f(S):
        for i in range(n): r=b*(1-i/n); S.box(-r,r,h*i/n-(3 if i==0 else 0),h*(i+1)/n,-r,r,mat,4.,'d')
        S.face([(-1.2,0,b+.05),(1.2,0,b+.05),(1.2,3,b+.05),(-1.2,3,b+.05)],'darkdoor',None,2) if n>20 else None
    return f
prefab('pyramidA',pyr(34,44,34,'sandstone'),1024,0,[['box',0,0,34,34,50]]); prefab('pyramidB',pyr(22,29,24,'sandstone'),512,0,[['box',0,0,22,22,40]])
def pcol(S,x,z,y,h,r): S.lathe((x,y,z),[(r*1.5,-.4),(r*1.5,.25),(r*1.05,.3),(r*1.1,1.2)],'sandstone',14); S.lathe((x,y,z),[(r*1.1,1.2),(r,h-2.2)],'glyph',14,r*4.2); S.lathe((x,y,z),[(r,h-2.2),(r*1.05,h-1.9),(r*1.1,h-1.4),(r*1.75,h-.5),(r*1.75,h-.35)],'bluetile',14,1.6); S.box(x-r*1.2,x+r*1.2,y+h-.35,y+h,z-r*1.2,z+r*1.2,'sandstone')
prefab('pcolumn',lambda S:pcol(S,0,0,0,8,.85),512,0,[['cyl',0,0,1.1,8]])
def temple2(S):  # pylon gate and painted hall you can walk through
    for s in(-1,1):
        q=lambda x,y,z,k:(s*x,y,z); a=[(3,0,3),(14,0,3),(13,13,2.2),(3.6,13,2.2)]; b=[(3,0,-1),(14,0,-1),(13,13,-.4),(3.6,13,-.4)]; A=[(s*x,y,z) for x,y,z in a];B=[(s*x,y,z) for x,y,z in b]
        S.face(A if s>0 else A[::-1],'glyph',None,6); S.face(B[::-1] if s>0 else B,'sandstone',None,4); S.face([A[1],B[1],B[2],A[2]][::s],'sandstone',None,4); S.face([B[0],A[0],A[3],B[3]][::s],'sandstone',None,4); S.face([A[3],A[2],B[2],B[3]][::s],'sandstone',None,4); S.box(min(s*3.3,s*13.4),max(s*3.3,s*13.4),12.9,13.6,-.7,2.5,'sandstone',3)
        S.rod((s*8,0,3.6),(s*8,17,3.4),.18,'redwood',8); cloth(S,[(s*8,16.8,3.4),(s*8+2.6,16.2,3.6),(s*8+2.4,15,3.4),(s*8,15.2,3.4)],'redcloth')
    S.box(-3.4,3.4,8,10.6,-.6,2.6,'glyph',5); S.lathe((0,9.4,2.65),[(0,0)],'gold') if 0 else None
    for z in(-6,-11,-16,-21):
        for x in(-9,-3.6,3.6,9): pcol(S,x,z,0,8.4,.8)
    S.box(-11,11,8.4,9.3,-23,-4,'sandstone',4); S.box(-11.4,11.4,9.3,9.7,-23.4,-3.6,'glyph',4); S.box(-11,11,-.6,.1,-24,4,'palestone',3)
    for s in(-1,1): S.box(min(s*11,s*12),max(s*11,s*12),0,8.4,-24,-1,'glyph',5)
    S.box(-12,12,0,8.4,-25,-24,'glyph',5); pan(S,0,0,-24,4,5.6,0,'scarabdoor',.03); [lamp(x,3,z,'fire',.5) for x,z in((-6,-8),(6,-8),(-6,-18),(6,-18))]
prefab('nile_temple',temple2,2048,.0,[['box',-8.5,1,5.6,2.2,13],['box',8.5,1,5.6,2.2,13],['box',-11.5,-12.5,.6,11.6,8],['box',11.5,-12.5,.6,11.6,8],['box',0,-24.5,12,.6,8]]+[['cyl',x,z,1.,8] for x in(-9,-3.6,3.6,9) for z in(-6,-11,-16,-21)],[[0,-10,11.8,14,.1,.1]])
def sphinx(S):   # lying lion with a striped headcloth
    S.box(-1.6,1.6,-.4,.9,-3.4,3.2,'sandstone',3); rounded(S,(0,2.0,-1.0),1.25,1.2,2.4,'palestone',1,14,9,.03); [tube(S,[(s*.75,1.5,.8),(s*.8,1.25,2.4),(s*.8,1.2,3.0)],[.5,.42,.36],'palestone',9) for s in(-1,1)]; [rounded(S,(s*1.0,1.7,-2.4),.6,.9,1.0,'palestone',2,10,7,.03) for s in(-1,1)]
    rounded(S,(0,3.0,.8),.8,1.0,.75,'palestone',3,12,8,.02); rounded(S,(0,4.1,1.0),.62,.72,.62,'palestone',4,14,9,.01)
    S.lathe((0,3.2,.78),[(1.1,0),(1.12,.7),(.86,1.45),(.4,1.72),(0,1.75)],'headcloth',18,1.2,2.2,PI*2-1.6*0-1.3); tube(S,[(0,4.7,1.5),(0,5.0,1.75)],[.12,.05],'gold',6); [S.box(s*.26-.1,s*.26+.1,4.16,4.24,1.52,1.6,'iron',1) for s in(-1,1)]; tube(S,[(1.2,1.4,-3.2),(1.7,1.2,-2.0),(1.6,1.1,-1.0)],[.14,.12,.1],'palestone',6)
prefab('sphinx',sphinx,512,0,[['box',0,-.2,1.7,3.3,4]])
def mud(w,d,h,fl,aw):
    def f(S):
        S.box(-w/2,w/2,-.4,h,-d/2,d/2,'mudplaster',3); [S.box(a,b,h,h+.7,c,e,'mudplaster',3) for a,b,c,e in((-w/2,w/2,d/2-.25,d/2),(-w/2,w/2,-d/2,-d/2+.25),(-w/2,-w/2+.25,-d/2,d/2),(w/2-.25,w/2,-d/2,d/2))]
        grid(S,w,d,h,fl,3,'w_grid','woodl','bluewood' if fl>1 else 'greenwood',1.2,.75,1.0,True,(1,)); pan(S,0,0,d/2,1.1,2.1,0,'door_blue'); bx(S,0,2.1,2.25,d/2,1.4,.12,0,'woodd'); [S.rod((-w/2+.5+i*(w-1)/5,h-.3,d/2-.1),(-w/2+.5+i*(w-1)/5,h-.3,d/2+.6),.07,'woodd',6) for i in range(6)]
        if aw: cloth(S,[(-w/2+.1,2.9,d/2+.02),(w/2-.1,2.9,d/2+.02),(w/2-.1,2.4,d/2+1.9),(-w/2+.1,2.4,d/2+1.9)][::-1],aw); [S.rod((s*(w/2-.15),0,d/2+1.85),(s*(w/2-.15),2.4,d/2+1.85),.05,'woodd',5) for s in(-1,1)]
        pot(S,-w/2+.4,d/2+.5,0,.32,'dryleaf',1.4); S.lathe((w/2-.5,0,d/2+.5),[(.12,0),(.32,.3),(.3,.62),(.14,.8),(.2,.9),(0,.9)],'terracotta',12); S.lathe((w*.2,h,0),[(.8,0),(.8,.7),(.4,1.2),(0,1.4)],'mudplaster',12); lantern(S,.95,1.6,d/2+.2,.5)
    return f
for n,a in(('mudA',(6,5,3.4,1,'redcloth')),('mudB',(6.6,5.4,6.2,2,'bluecloth')),('mudC',(5.4,5,3.2,1,None)),('mudD',(7,5.6,6.0,2,'greencloth'))): prefab(n,mud(*a),768,.03,[['box',0,0,a[0]/2+.1,a[1]/2+.1,a[2]+1]])
def felucca(S): hull(S,0,0,0,1.8,'whitewood'); S.rod((-.4,.3,0),(-.4,4.6,0),.09,'woodd'); S.rod((-3.2,2.0,0),(3.4,9.4,0),.07,'woodd'); cloth(S,[(-3.1,2.2,.02),(3.0,1.8,.7),(3.3,9.2,.02)],'cream')
prefab('felucca',felucca,0,0,[['box',0,0,2.8,1.1,1.5]])
def obelisk(S): S.box(-1.3,1.3,-.5,.9,-1.3,1.3,'sandstone'); S.lathe((0,.9,0),[(1.05,0),(.72,11),(0,12.6)],'glyph',4,4.,PI/4)
prefab('obelisk',obelisk,512,.02,[['box',0,0,1.3,1.3,12]])
def camel(S): rounded(S,(0,1.7,0),1.15,.62,.5,'camel',1,14,9,.03); rounded(S,(-.05,2.35,0),.4,.42,.32,'camel',2,10,7,.02); tube(S,[(1.0,1.8,0),(1.6,1.7,0),(1.95,2.3,0),(2.1,2.8,0)],[.3,.24,.18,.17],'camel',9); rounded(S,(2.35,2.85,0),.42,.2,.17,'camel',3,10,7,.02); [tube(S,[(x,1.5,z),(x+.05,.8,z),(x,.05,z)],[.2,.12,.1],'camel',7) for x in(-.75,.75) for z in(-.28,.28)]; S.box(-.6,.6,2.0,2.3,-.55,.55,'carpetR',1); cloth(S,[(-.6,2.2,.56),(.6,2.2,.56),(.55,1.3,.66),(-.55,1.3,.66)],'carpetR')
prefab('camel',camel,256,0,[['box',.3,0,1.6,.5,2.6]])
def pharaohS(S): S.box(-1.7,1.7,-.4,1.0,-1.7,1.9,'sandstone'); S.box(-1.3,1.3,1.0,3.0,-1.5,-.1,'glyph',3); [S.box(s*.55-.36,s*.55+.36,1.0,2.7,.3,1.0,'palestone') for s in(-1,1)]; [S.box(s*.55-.36,s*.55+.36,2.5,3.1,-.9,1.0,'palestone') for s in(-1,1)]; rounded(S,(0,4.1,-.7),1.0,1.4,.62,'palestone',1,14,9,.02); [tube(S,[(s*1.0,4.7,-.7),(s*1.15,3.7,-.4),(s*.6,3.2,.6)],[.34,.3,.24],'palestone',8) for s in(-1,1)]; rounded(S,(0,5.9,-.55),.52,.62,.5,'palestone',2,12,8,.01); S.lathe((0,5.0,-.66),[(.95,0),(.95,.7),(.72,1.35),(.3,1.6),(0,1.6)],'headcloth',18,1.2,2.3,PI*2-1.4); S.lathe((0,6.4,-.6),[(.5,0),(.62,.8),(.36,1.4),(.12,1.9),(0,2.0)],'gold',14)
prefab('pharaoh_s',pharaohS,512,.02,[['box',0,0,1.8,1.9,7]])
def tomb(S):
    room(S,22,36,9,'glyph','sandstone','sandstone',5.); [pcol(S,s*6.5,z,0,9,.8) for s in(-1,1) for z in(-12,-5,2,9)]; [(S.lathe((s*4.4,0,z),[(.5,0),(.4,.2),(.2,.9),(.55,1.15),(.6,1.3),(0,1.2)],'gold',12),flame(S,s*4.4,1.2,z,1.)) for s in(-1,1) for z in(-14,-4,7)]
    stairs(S,-3,3,0,1.2,-11.6,-14,4,'sandstone'); S.box(-5,5,0,1.2,-18,-14,'sandstone'); pan(S,0,1.2,-18,4.6,6.4,0,'scarabdoor',.05)
prefab('room_tomb',tomb,1024,0,walls(22,36,9)+[['cyl',s*6.5,z,1.,9] for s in(-1,1) for z in(-12,-5,2,9)],[[0,0,11,18,0,0],[0,-12.8,3,1.2,0,1.2],[0,-16,5,2,1.2,1.2]])
prefab('tombdoor',lambda S:([S.box(s*3-1.4*(s<0)-0*(s>0),s*3+1.4*(s>0),-.5,5.4,-2,1.2,'sandstone',3) for s in(-1,1)],S.box(-4.8,4.8,5.0,6.6,-2,1.4,'glyph',4),pan(S,0,0,-.6,6,5.2,0,'scarabdoor'),S.box(-3.2,3.2,-.5,.12,-1,2.6,'palestone')),512,.03,[['box',0,-1.2,4.6,.9,6],['box',-3.7,0,.8,1.4,6],['box',3.7,0,.8,1.4,6]])
finish('kit_egypt')
