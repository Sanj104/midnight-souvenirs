# Our own anime-style heads: a smooth sculpted head, a drawn face and chunky hair locks.
import numpy as np, math, cairocffi as cairo, cv2
from scipy.spatial import cKDTree
ip=np.interp
C=lambda h:np.array([int(h[i:i+2],16) for i in(0,2,4)],float)/255
SM=lambda a,b,x:(lambda k:k*k*(3-2*k))(np.clip((np.asarray(x,float)-a)/(b-a),0,1))
YY=[0,.03,.07,.12,.20,.30,.42,.55,.68,.80,.90,.97,1.0]
WW=[.035,.095,.155,.215,.285,.340,.375,.392,.385,.335,.240,.125,.0]
FF=[.285,.325,.340,.348,.355,.362,.362,.378,.372,.318,.225,.115,.0]
BB=[.20,.10,.02,-.07,-.20,-.32,-.41,-.45,-.44,-.385,-.27,-.14,0]
MX=[.25,.20,.16,.11,.05,.0,-.02,-.03,-.03,-.02,-.01,0,0]
from scipy.interpolate import PchipInterpolator as PC
fw,ff,fb,fm=[PC(YY,a) for a in(WW,FF,BB,MX)]
def surf(az,y,g=0.):   # head surface; az 0 = nose, + = right; y 0 chin .. 1 crown (below 0 = hanging straight)
    az=np.asarray(az,float); y=np.asarray(y,float); az,y=np.broadcast_arrays(az,y); yc=np.clip(y,0,1); low=np.clip(.45-y,0,3)
    hang=g>0 if np.isscalar(g) else True
    if hang: yc=np.maximum(yc,.42)
    m=fm(yc); f=fw(yc)
    c,s=np.cos(az),np.sin(az); e=.90
    X=np.where(c>0,m+(ff(yc)-m)*np.abs(c)**e,m-(m-fb(yc))*np.abs(c)**.95); Z=f*np.sign(s)*np.abs(s)**e
    P=np.stack([X,np.broadcast_to(y,X.shape),Z],-1).astype(float)
    if np.ndim(g) or g:
        d=np.stack([np.cos(az),SM(.5,1.,y)*2.2*np.clip((y-.5)*2,0,1),np.sin(az)],-1); d/=np.linalg.norm(d,axis=-1,keepdims=True); P=P+d*np.asarray(g)[...,None]
    return P
def quads(n,m,wrap=True,o=0):
    return [[o+i*m+j,o+(i+1)*m+j,o+(i+1)*m+(j+1)%m,o+i*m+(j+1)%m] for i in range(n-1) for j in range(m if wrap else m-1)]
UA=lambda az:np.where(np.abs(az)<1.25,.5+az/1.25*.36,.5+np.sign(az)*(.36+(np.abs(az)-1.25)/(math.pi-1.25)*.135))
def mouth(c,p,rgb,glow,dark,kid,deep):
    glow(0,.232,.020,dark,.55,.9); c.set_line_width(.007); rgb(dark*.9,.9); c.move_to(-.012,.226); c.curve_to(-.004,.219,.004,.219,.012,.226); c.stroke()
    # a small friendly smile
    my=.135; mw=.058 if kid else .062; lip=C(p['lip']) if 'lip' in p else np.array([.62,.22,.22]) if not deep else np.array([.35,.10,.10])
    if kid or p.get('makeup'):
        c.new_path(); c.move_to(-mw,my+.012); c.curve_to(-mw*.4,my+.002,mw*.4,my+.002,mw,my+.012); c.curve_to(mw*.7,my-.040,-mw*.7,my-.040,-mw,my+.012); c.close_path(); c.save(); c.clip_preserve(); rgb([.55,.16,.18]); c.paint(); glow(0,my-.036,.034,np.array([.95,.50,.48]),1.); rgb([1,1,1]); c.rectangle(-mw*.6,my-.004,mw*1.2,.02); c.fill(); c.restore()
        c.set_line_width(.0075); rgb(lip*.55); c.move_to(-mw*1.05,my+.014); c.curve_to(-mw*.4,my+.002,mw*.4,my+.002,mw*1.05,my+.014); c.stroke()
    else: c.set_line_width(.0085); rgb(lip*.6); c.move_to(-mw,my+.010); c.curve_to(-mw*.5,my-.010,mw*.5,my-.010,mw,my+.010); c.stroke()
def face_tex(p,S,girl,kind):   # draws the face flat, then wraps it on the head
    K=1500; w,h=int(.84*K),int(1.0*K); sf=cairo.ImageSurface(cairo.FORMAT_ARGB32,w,h); c=cairo.Context(sf); c.scale(K,-K); c.translate(.42,-1.0); sk=C(p['skin']); 
    rgb=lambda q,a=1.:c.set_source_rgba(*[float(x) for x in np.clip(q,0,1)],a)
    rgb(sk); c.paint(); hairc=C(p['hair']); ec=np.clip(C(p['eye'])*1.25+.06,0,1); dark=sk*np.array([.80,.60,.58]); deep=np.mean(sk)<.45
    def glow(x,y,r,q,a,sx=1.):
        c.save(); c.translate(x,y); c.scale(sx,1); g=cairo.RadialGradient(0,0,0,0,0,r); g.add_color_stop_rgba(0,*q,a); g.add_color_stop_rgba(.45,*q,a*.7); g.add_color_stop_rgba(1,*q,0); c.set_source(g); c.arc(0,0,r,0,7); c.fill(); c.restore()
    kid=kind=='kid'; old=kind=='old'
    ex=.168; ey={'kid':.365,'ad':.385,'old':.39}[kind]; ew={'kid':.158,'ad':.128,'old':.112}[kind]; eh={'kid':.172 if girl else .158,'ad':.130 if girl else .104,'old':.075}[kind]
    bl=np.array([.95,.42,.40]) if not deep else np.array([.85,.32,.25])
    for s in(-1,1) if not p.get('evil') else (): glow(s*.215,ey-eh*.5-.055,.085,bl,.42 if kid or girl else .22,1.25)
    if p.get('evil'):   # dark sockets, angry brows, a toothy grin; the glowing eyes are separate
        dk=sk*.42
        if p['evil']==1:
            for s in(-1,1):
                glow(s*.165,.39,.17,dk,.85,1.1); c.save(); c.translate(s*.16,.385); c.scale(s,1); c.new_path(); c.move_to(-.115,.000); c.curve_to(-.02,.085,.08,.125,.17,.115); c.curve_to(.10,.165,-.02,.135,-.125,.055); c.close_path(); rgb(C(p['hair'])*.5 if p['style']!='bald' else sk*.25); c.fill(); c.set_line_width(.007); rgb(dk*.7); c.move_to(-.10,-.075); c.line_to(-.03,-.11); c.stroke(); c.restore()
            glow(0,.232,.022,dk,.7); mw=.115; c.new_path(); c.move_to(-mw,.165); c.curve_to(-mw*.4,.125,mw*.4,.125,mw,.165); c.curve_to(mw*.75,.070,-mw*.75,.070,-mw,.165); c.close_path(); c.save(); c.clip_preserve(); rgb([.16,.04,.07]); c.paint(); rgb([1,.97,.88])
            for k in range(-4,5): x=k*.024; c.new_path(); c.move_to(x-.012,.17); c.line_to(x+.012,.17); c.line_to(x,.112 if abs(k)!=2 else .088); c.close_path(); c.fill()
            c.restore(); c.set_line_width(.009); rgb(dk*.5); c.stroke()
        else:
            for s in(-1,1): glow(s*.165,.39,.19,dk,.95,1.15)
    ink=np.array([.16,.09,.09]) if not old else np.array([.30,.22,.20])
    for s in(-1,1) if not p.get('evil') else ():
        c.save(); c.translate(s*ex,ey); c.scale(s,1)   # +x is towards the ear
        a,b=ew/2,eh/2
        def eye():
            c.new_path(); c.move_to(-a*.92,-b*.10); c.curve_to(-a*.86,b*.62,-a*.40,b*1.0,a*.05,b*1.0); c.curve_to(a*.62,b*1.0,a*.98,b*.62,a*1.0,b*.12); c.curve_to(a*.96,-b*.55,a*.62,-b*.98,a*.12,-b*1.0); c.curve_to(-a*.45,-b*1.0,-a*.84,-b*.66,-a*.92,-b*.10); c.close_path()
        c.save(); eye(); c.clip(); rgb([.99,.985,.98]); c.paint()
        # iris
        iw=a*.80 if kid or girl else a*.68; ih=b*1.0; ix=-a*.0; iy=-b*.02
        c.save(); c.translate(ix,iy); c.scale(iw,ih); g=cairo.LinearGradient(0,1,0,-1); g.add_color_stop_rgb(0,*(ec*.28)); g.add_color_stop_rgb(.42,*(ec*.72)); g.add_color_stop_rgb(1,*np.clip(ec*1.45+.12,0,1)); c.arc(0,0,1,0,7); c.set_source(g); c.fill(); c.set_line_width(.10); c.arc(0,0,.95,0,7); rgb(ec*.25); c.stroke()
        rgb(ec*.16); c.save(); c.translate(0,.06); c.scale(.40,.46); c.arc(0,0,1,0,7); c.fill(); c.restore()
        c.save(); c.translate(0,-.58); c.scale(.62,.26); c.arc(0,0,1,0,7); rgb(np.clip(ec*1.6+.25,0,1),.60); c.fill(); c.restore()
        c.restore()
        g=cairo.LinearGradient(0,b,0,b*.35); g.add_color_stop_rgba(0,.25,.20,.38,.62); g.add_color_stop_rgba(1,.25,.20,.38,0); c.set_source(g); c.paint()
        c.restore()
        # sparkle, on the same side in both eyes
        for x,y,rx,ry,al in((-.30*s,.40,.27,.27,1),(.30*s,-.42,.14,.13,.92)):
            c.save(); c.translate(ix+x*iw,iy+y*ih); c.scale(rx*iw*1.15,ry*ih*(.92)); c.arc(0,0,1,0,7); rgb([1,1,1],al); c.fill(); c.restore()
        # upper lash: a tapering stroke with a flick
        t=.034 if kid else .027; t*=1.12 if girl else .92; t*=.62 if old else 1
        c.new_path(); c.move_to(-a*1.0,b*.02); c.curve_to(-a*.90,b*.72,-a*.42,b*1.06,a*.05,b*1.06); c.curve_to(a*.60,b*1.06,a*.98,b*.72,a*1.10,b*(.16 if girl else .20)); 
        if girl: c.curve_to(a*1.16,b*.14,a*1.26,b*.22,a*1.38,b*.40); c.curve_to(a*1.20,b*.52,a*1.14,b*.74,a*1.02,b*.86)
        else: c.line_to(a*1.12,b*.42)
        c.curve_to(a*.80,b*1.06+t*.8,a*.42,b*1.06+t,a*.02,b*1.06+t); c.curve_to(-a*.52,b*1.06+t,-a*.94,b*.80,-a*1.0,b*.02); c.close_path(); rgb(ink); c.fill()
        c.set_line_cap(cairo.LINE_CAP_ROUND); c.set_line_width(.006); rgb(dark*.8,.8); c.move_to(-a*.62,b*1.06+t+.012); c.curve_to(-a*.2,b*1.06+t+.028,a*.5,b*1.06+t+.026,a*.92,b*.98+t*.6); c.stroke()
        c.set_line_width(.0075 if girl else .006); rgb(ink,.75); c.move_to(a*.10,-b*1.02); c.curve_to(a*.50,-b*1.02,a*.78,-b*.78,a*.92,-b*.42); c.stroke()
        # brow
        by=b*1.06+t+(.062 if kid else .050); bw=(.013 if girl else .021)*p.get('brow',1); bc=C(p['browc']) if 'browc' in p else hairc*.8+.04
        if np.mean(bc)<np.mean(sk)*.35 and deep: bc=bc*.8
        c.new_path(); c.move_to(-a*.80,by-.006); c.curve_to(-a*.2,by+.026,a*.55,by+.030,a*1.10,by-.010); c.curve_to(a*.55,by+.030-bw*1.1,-a*.2,by+.026-bw*1.5,-a*.80,by-.006-bw); c.close_path(); rgb(bc); c.fill(); c.restore()
        if old:
            for k in(0,1): c.set_line_width(.005); rgb(dark,.7); c.move_to(s*(ex+a*1.35),ey-.005-k*.022); c.line_to(s*(ex+a*1.75),ey+.012-k*.040); c.stroke()
            c.set_line_width(.006); rgb(dark,.6); c.move_to(s*.085,.235); c.curve_to(s*.12,.21,s*.135,.18,s*.135,.15); c.stroke()
    if p.get('freckle'):
        for s in(-1,1):
            for x,y in((.15,.235),(.19,.25),(.235,.237),(.17,.212),(.215,.215)): c.arc(s*x,y,.0055,0,7); rgb(dark,.75); c.fill()
    if not p.get('evil'): mouth(c,p,rgb,glow,dark,kid,deep)
    a=np.frombuffer(sf.get_data(),np.uint8).reshape(h,sf.get_stride()//4,4)[:,:w,:3][...,::-1].astype(np.float32)/255
    vv,uu=np.mgrid[0:S,0:S]; u=(uu+.5)/S; y=1-(vv+.5)/S; d=u-.5; az=np.where(np.abs(d)<.36,d/.36*1.25,np.sign(d)*(1.25+(np.abs(d)-.36)/.135*(math.pi-1.25))); P=surf(az.clip(-math.pi,math.pi),y); z=P[...,2]
    a=cv2.GaussianBlur(a,(0,0),.7) if S<900 else a
    t=cv2.remap(a,((z+.42)*K).astype(np.float32),((1-y)*K).astype(np.float32),cv2.INTER_AREA); fr=SM(1.42,1.25,np.abs(az))[...,None]; t=t*fr+sk*(1-fr)
    return t
def head(p):   # verts, faces, uv, normals in head units
    A=np.unique(np.concatenate([np.linspace(-math.pi,-1.4,9),np.linspace(-1.4,1.4,37),np.linspace(1.4,math.pi,9)])); Y=np.array([0,.012,.03,.05,.075,.10,.13,.16,.19,.215,.235,.255,.28,.31,.35,.39,.43,.47,.52,.57,.62,.68,.74,.80,.86,.91,.95,.98,1.]); a,y=np.meshgrid(A,Y); P=surf(a,y)
    nz=np.exp(-(a/.075)**2)*(np.where(y<.232,np.exp(-((y-.232)/.020)**2),np.exp(-((y-.232)/.085)**2))); P[...,0]+=.030*nz
    for s in(-1,1): P[...,0]-=.012*np.exp(-((P[...,2]-s*.165)/.075)**2-((y-.375)/.085)**2)*(np.cos(a)>0)
    q=P.reshape(-1,3); m=len(A); F=[[i*m+j,(i+1)*m+j,(i+1)*m+j+1,i*m+j+1] for i in range(len(Y)-1) for j in range(m-1)]; U=np.stack([UA(a)*.5,y],-1).reshape(-1,2)
    b=len(q); q=np.concatenate([q,[[ .24,-.004,0]]]); U=np.concatenate([U,[[.01,.5]]]); F+=[[b,j,j+1,j+1] for j in range(m-1)]
    N=q-np.array([-.02,.47,0]); N[:,1]*=.55; N/=np.linalg.norm(N,axis=1,keepdims=True)
    # ears
    for s in(-1,1) if not(p.get('evil')==2 or p.get('nemes') or (p.get('hat') or ' ')[0]=='scarf') else ():
        o=len(q); E=[]; EN=[]
        for i in range(6):
            t=i/5
            for j in range(10): th=j/10*2*math.pi; rr=[1,1.0,.95,.80,.52,.05][i]; E.append([-.03+.050*rr*math.cos(th)-.03*t,.345+.080*rr*math.sin(th)+.010*t,s*(.350+.060*math.sin(t*1.5))]); EN.append([math.cos(th)*.6,math.sin(th)*.6,s*(.3+t)])
        q=np.concatenate([q,E]); en=np.array(EN); N=np.concatenate([N,en/np.linalg.norm(en,axis=1,keepdims=True)]); U=np.concatenate([U,np.tile([.004,.5],(60,1))]); F+=[f if s>0 else f[::-1] for f in quads(6,10,True,o)]
    return q,np.array(F),U,N
class Hair:
    def __init__(s,col,seed): s.q=np.random.default_rng(seed); s.c=np.array(col); s.P=[];s.N=[];s.C=[];s.F=[];s.n=0
    def add(s,P,N,C_,F): s.P.append(np.asarray(P,float)); N=np.asarray(N,float); s.N.append(N/np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-9)); s.C.append(np.clip(C_,0,1)); s.F+=[[k+s.n for k in f] for f in F]; s.n+=len(P)
    def tone(s,y,edge): # shine band and darker roots/edges
        sh=np.exp(-((y-.80)/.045)**2); return (.86+.16*SM(.1,.9,edge))*(1+.0*y)+sh*edge*.0, sh*edge
    def strip(s,pts,nor,w,th,k=0,shine=True):   # a pointed lock with a ridge along the middle
        n=len(pts); t=np.gradient(pts,axis=0); t/=np.linalg.norm(t,axis=1,keepdims=True)+1e-9; nor=nor-t*(nor*t).sum(1,keepdims=True); nor/=np.linalg.norm(nor,axis=1,keepdims=True)+1e-9; sd=np.cross(t,nor)
        prof=[(-1,0,.0),(-.55,.75,.75),(0,1,1),(.55,.75,.75),(1,0,.0),(0,-.45,.0)]; P=[];N=[];Cc=[]; tn=1+s.q.uniform(-.07,.07)
        for i in range(n):
            for a,b,e in prof:
                P.append(pts[i]+sd[i]*w[i]*a+nor[i]*th*b*min(1,w[i]/w.max()*1.2)); N.append(nor[i]*(b+.55)+sd[i]*a*.75)
                sh=np.exp(-((pts[i][1]-.79-.018*math.sin(k*2.1))/.036)**2)*e**2 if shine else 0; g=(.70+.30*e)*tn*(1.0-.12*(i/(n-1))**2*0)
                Cc.append(s.c*g*(1+.45*sh)+sh*.13)
        s.add(P,N,np.array(Cc),[f[::-1] for f in quads(n,6)])
    def lock(s,az0,az1,y1,w,g=.05,flick=0.,th=.030,y0=.97,k=0,n=11,wave=0,taper=.42,bell=0.,shine=True):
        u=np.linspace(0,1,n); y=y0+(y1-y0)*u**1.15; az=az0+(az1-az0)*SM(0,1,u)+wave*np.sin(u*9+k); gg=g*(.55+.45*SM(0,.3,u))+flick*SM(.55,1,u)**1.5+bell*u; P=surf(az,y,gg); Q=surf(az,y,gg+.05); W=w*np.minimum(SM(-.15,.30,u),1)*np.where(u<taper,1,np.sqrt(np.clip((1-u)/(1-taper),0,1)))+.0015
        s.strip(P,Q-P,W,th,k,shine)
    def cap(s,line,g=.035,m=48,n=12):   # smooth shell under the locks; line(az) = lowest height
        a=np.linspace(-math.pi,math.pi,m,endpoint=False); P=[];N=[]
        for i in range(n):
            t=i/(n-1); y=1-(1-np.array([line(x) for x in a]))*np.sin(t*math.pi/2); p=surf(a,y,g if i<n-1 else .004); P.append(p); d=p-np.array([-.02,.45,0]); N.append(d)
        P=np.concatenate(P); N=np.concatenate(N); y=P[:,1]; sh=np.exp(-((y-.80)/.035)**2)[:,None]; s.add(P,N,np.tile(s.c*.84,(len(P),1))*(1+.25*sh)+sh*.08,quads(n,m))
    def puff(s,c,r,sq=1.):
        P=[];N=[];Cc=[]
        for i in range(7):
            f=i/6*math.pi
            for j in range(9): a=-j/9*2*math.pi; d=np.array([math.sin(f)*math.cos(a),math.cos(f)*sq,math.sin(f)*math.sin(a)]); P.append(np.array(c)+d*r); o=(np.array(c)-np.array([-.02,.5,0])); N.append(d+o*1.0); Cc.append(s.c*(.90+.16*d[1])+.10*max(0,d[1]-.72))
        s.add(P,N,np.array(Cc)*(1+s.q.uniform(-.05,.05)),quads(7,9))
def hair(p,girl):
    c=C(p['hair']); c=np.clip(c**.72*1.02+.02,0,1); H=Hair(c,p['seed']); st=p['style']; q=H.q; ht=p.get('hat'); r=lambda a:q.uniform(-a,a)
    base=lambda x:float(ip(abs(x),[0,.75,1.1,1.45,1.8,2.4,3.15],[.76,.72,.55,.42,.22,.12,.10]))
    if st=='bald': return H
    def bangs(tips,w=.075,part=None,g=.055,sw=.10):
        n=len(tips); az=np.linspace(-1.02,1.02,n)
        for i in np.argsort([-abs(a) for a in az]):
            a=az[i]; d=sw*(1 if part is None else np.sign(a-part)*1.6); H.lock(a*.55+(part or 0)*.35,a+d+r(.03),tips[i]+r(.012),w*(1+r(.12)),g+.012*(i%2),.012,.028,k=i)
    def sides(y,w=.075,g=.05,flick=.0,bell=0,wave=0,n=2):
        for s in(-1,1):
            for j in range(n): H.lock(s*(.85+.25*j),s*(1.22+.24*j),y+.05*j+r(.02),w,g+.010*j,flick,.030,k=j,wave=wave,bell=bell,n=14)
    def back(y,n,w,g=.05,flick=0,bell=0,wave=0,lay=1,dy=.05,a0=1.55):
        for l in range(lay):
            m=n-l*2; A=np.linspace(a0,2*math.pi-a0,m)
            for i in np.argsort([abs(a-math.pi) for a in A]): a=A[i]; H.lock(a+r(.05),a+r(.10),y+dy*(i%2)+l*.22+r(.03),w*(1+r(.15)),g+.018*l+.010*(i%2),flick*(1+r(.4)),.034,k=i,wave=wave,bell=bell,n=14)
    if st in('messy','short','crop'):
        H.cap(base)
        if st=='messy': bangs([.47,.555,.585,.60,.565,.60,.55,.46],.088); sides(.30,.075,.05,.05); back(.10,9,.12,.05,.10,lay=3); 
        elif st=='short': bangs([.52,.63,.68,.66,.69,.64,.53],.092,-.35,.055); sides(.40,.07,.04); back(.12,9,.115,.04,.02,lay=2)
        else: bangs([.60,.70,.73,.73,.70,.60],.10,None,.035,.03); sides(.46,.075,.03); back(.16,9,.12,.03,.0,lay=2)
        if st=='messy' and not ht:
            for i,(a,l) in enumerate(((.3,.10),(-.7,.09),(2.0,.12),(3.4,.13),(4.6,.12))):  # little tufts on top
                u=np.linspace(0,1,8); b=surf(a,.93,.03); d=np.array([math.cos(a)*.9,.9,math.sin(a)*.9]); P=b+np.outer(u,d)*l*1.3+np.outer(u**2,[-.02,-.10,0])*l*4; H.strip(P,np.tile([math.cos(a)*.3,.6,math.sin(a)*.3],(8,1)),.055*(1-u)**.7+.0015,.022,i)
    elif st in('curly','afro'):
        big=st=='afro'; g=.12 if big else .07; H.cap(base,.03); n=95 if big else 80; gold=math.pi*(3-5**.5); ln=lambda x:base(x)-(.02 if big else .05)
        for i in range(n):
            t=(i+.5)/n; y=1.02-t*.95; a=(i*gold+math.pi)%(2*math.pi)-math.pi
            if y<ln(a)+.03: continue
            fr=abs(a)<1.0 and y<.86; P=surf(a,min(y,1.),(g*(.55 if fr else 1.)+r(.015))); H.puff(P,(.105 if big else .088)*(1+r(.15))*(.82 if fr else 1))
        for i,a in enumerate(np.linspace(-1.0,1.0,8)): H.puff(surf(a,.72-.05*abs(a)+r(.015),.045),.060*(1+r(.15)))
        for s in(-1,1): 
            for j in range(3): H.puff(surf(s*(1.25+.18*j),.52-.10*j,.05),.068)
    elif st in('bob','long','wavy'):
        hl=p.get('hl',1); H.cap(base,.035); wv=.07 if st=='wavy' else 0
        if p.get('fringe'): bangs([.44,.525,.53,.535,.53,.535,.53,.525,.44],.074,None,.055,.0)
        elif st=='long': bangs([.40,.52,.57,.60,.60,.57,.52,.40],.082,-.05,.055)
        else: bangs([.43,.54,.60,.655,.66,.60,.54,.43],.088,.30,.055)
        y={'bob':.02,'long':-.62,'wavy':-.36}[st]; y=.45-(.45-y)*hl
        sides(y+(.06 if st=='bob' else .25),.085,.055,-.02 if st=='bob' else .0,.0 if st=='bob' else .02,wv,3)
        back(y,11,.115,.055,-.03 if st=='bob' else .02,.0 if st=='bob' else .05,wv,2 if st=='bob' else 3,.03,1.5)
    elif st in('pony','bun','braids'):
        H.cap(base,.040); bangs([.40,.53,.58,.61,.60,.57,.52,.40],.080,.12,.055); sides(.20,.050,.05,.01,n=1)
        ty=.62 if st!='bun' else .84; tie=surf(math.pi,ty,.05) if st!='bun' else np.array([-.30,.98,0])
        if st!='braids':
            for i,a in enumerate(np.linspace(.75,2*math.pi-.75,13)):  # combed back to the tie
                u=np.linspace(0,1,9); s0=surf(a,.95 if 2<a<4.2 else ip(abs((a+math.pi)%(2*math.pi)-math.pi),[.75,1.4,2.2],[.86,.50,.25]),.045); P=[]
                for t in u: x=s0*(1-t)+tie*t; aa=math.atan2(x[2],x[0]+.02); P.append(surf(aa,np.clip(x[1],.05,.985),.050+.02*t))
                P=np.array(P); P[-2:]=[(P[-3]+tie)/2,tie]; H.strip(P,P-np.array([-.02,.5,0]),np.linspace(.085,.035,9),.022,i)
        if st=='bun': H.puff(tie+[-.03,.02,0],.155,.92)
        if st=='pony':
            for i in range(11):
                a=i/11*2*math.pi; u=np.linspace(0,1,14); L=.62*(1-.12*(i%3)); R=(.03+.085*np.sin(np.minimum(u*1.25+.1,1)*math.pi*.85)); P=np.stack([tie[0]-.02-.17*np.sin(u*2.2)-.0+R*math.cos(a)*.8,tie[1]+.05*np.sin(u*2.6)-L*u**1.5,R*math.sin(a)],-1); H.strip(P,np.tile([math.cos(a)-.2,.1,math.sin(a)],(14,1)),.055*np.where(u<.5,1,np.sqrt((1-u)/.5))+.0015,.022,i,False)
        if st=='braids':
            back(.12,9,.12,.035,-.01,lay=1)
            for s in(-1,1):
                for i in range(9):
                    t=i/8; H.puff([ip(t,[0,.3,1],[-.10,-.02,.10]),.20-t*.78,s*(.36+.05*math.sin(t*3)-.10*t)],.072*(1-.30*t),.80)
    if p.get('beardlen') or p.get('beard',0)>=.7: beard(H,p,min(1.,p.get('beardlen',.02)/.05))
    if ht:
        lim=.80; P=H.P
        for x in P: k=x[:,1]>lim-.02; x[k]=np.array([-.02,.45,0])+(x[k]-np.array([-.02,.45,0]))*np.array([.80,.78,.80])
    return H
def beard(H,p,l):
    c0=H.c; H.c=np.clip(C(p['beardc'])**.8,0,1) if 'beardc' in p else c0
    m=33; A=np.linspace(-1.22,1.22,m); n=13; P=[];N=[];K=[]; f=1-(np.abs(A)/1.22)**2; top=.088+.26*(np.abs(A)/1.22)**1.5; lob=.5+.5*np.cos(A*13.); bot=top-.05-(.10+.42*l)*f*(.74+.26*lob)
    for r in range(n):
        t=r/(n-1); y=top+(bot-top)*t; b=surf(A,np.maximum(y,.05)); lowr=np.maximum(0,.05-y); b[:,1]=y; b[:,0]-=lowr*.10; b[:,2]*=1-np.clip(lowr*1.0,0,.55); g=(.050+.012*lob)*np.sin(min(1,t*1.05+.06)*math.pi)**.6+.004; d=np.stack([np.cos(A),0*A,np.sin(A)],-1); P.append(b+d*g[:,None]); N.append(d+np.array([0,.25-.5*t,0])); K.append(H.c*(.78+.24*lob)[:,None]*(1.04-.12*t))
    H.add(np.concatenate(P),np.concatenate(N),np.concatenate(K),[q_[::-1] for q_ in quads(n,m,False)])
    for s in(-1,1): u=np.linspace(0,1,9); a=s*(.01+.40*u); P=surf(a,.188-.075*u**1.8,.0)+np.stack([np.cos(a),0*a,np.sin(a)],-1)*.026; H.strip(P,np.stack([np.cos(a),.1+0*a,np.sin(a)],-1),.030*np.sin(np.minimum(u*1.1+.45,1.6))*np.sqrt(1-u*.97)+.001,.020,0,False)
    H.c=c0
def hood(col,fine=False):   # headscarf: opens round the face
    M=96 if fine else 44; T=[-.02,0,.05,.10,.15]+list(np.linspace(.2,1,26)) if fine else [-.02,0,.05,.14,.28,.46,.66,.85,1.]; P=[];N=[]; o=np.array([-.02,.45,0]); a=-np.arange(M)/M*2*math.pi
    G=np.concatenate([surf(np.linspace(-math.pi,math.pi,73)[:,None],np.linspace(0,1,41)[None]).reshape(-1,3)]); D=G-o; R=np.linalg.norm(D,axis=1); tr=cKDTree(D/R[:,None])
    for i,t in enumerate(T):
        op=np.where(np.sin(a)>0,.80+.10*np.abs(np.cos(a)),1.02+.02*np.abs(np.cos(a))); th=op+(math.pi-op)*max(t,0); d=np.stack([np.cos(th),np.sin(th)*np.sin(a),np.sin(th)*np.cos(a)],-1); dd,ii=tr.query(d,k=4); rad=R[ii].mean(1); g=.055 if t>=0 else .012; g=g+.030*np.exp(-((t-.05)/.05)**2); P.append(o+d*(rad+g+.012*np.sin(a*3+t*7)*min(1,max(0,t)*4))[:,None]); N.append(d)
    P=np.concatenate(P); N=np.concatenate(N); cc=np.tile(C(col),(len(P),1)); return P,N,cc,np.array(quads(len(T),M))
