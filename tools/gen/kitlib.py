import bpy,sys,json,cv2,time,math,random,os,numpy as np
os.chdir('/home/claude/w3d'); W='/home/claude/MidnightSouvenirs/world/'
_k=open('kit.py').read(); exec(_k[:_k.index("B=[('shopA'")])
_pf=prefab; PI=math.pi; meta={}
def prefab(n,fn,ao=512,bev=.018,solid=(),plat=()):
    _pf(n,fn,ao,bev,solid); kit[n]['plat']=[list(p) for p in plat]
DIR=[((0,0,1),(1,0,0)),((1,0,0),(0,0,-1)),((0,0,-1),(-1,0,0)),((-1,0,0),(0,0,1))]
def pan(S,cx,y,cz,w,h,d,mat,off=.02,uv=None):
    n,r=DIR[d]; P=lambda a,b:(cx+r[0]*a+n[0]*off,y+b,cz+r[2]*a+n[2]*off); S.face([P(-w/2,0),P(w/2,0),P(w/2,h),P(-w/2,h)],mat,uv or [(0,0),(1,0),(1,1),(0,1)])
def bx(S,cx,y0,y1,cz,w,t,d,mat,off=0,sc=2.):   # a box lying against a wall facing d
    n,r=DIR[d]; a=(cx-r[0]*w/2+n[0]*off,cz-r[2]*w/2+n[2]*off); b=(cx+r[0]*w/2+n[0]*(off+t),cz+r[2]*w/2+n[2]*(off+t)); S.box(min(a[0],b[0]),max(a[0],b[0]),y0,y1,min(a[1],b[1]),max(a[1],b[1]),mat,sc)
def win(S,cx,y,cz,w,h,d,mat='w_four',trim='whitewood',sill=True,shut=None,on=None):
    pan(S,cx,y,cz,w,h,d,mat); r=DIR[d][1]
    for s in(-1,1): bx(S,cx+r[0]*s*(w/2+.05),y-.05,y+h+.05,cz+r[2]*s*(w/2+.05),.1,.07,d,trim)
    bx(S,cx,y+h,y+h+.12,cz,w+.2,.1,d,trim); sill and bx(S,cx,y-.12,y,cz,w+.3,.18,d,trim)
    if shut:
        for s in(-1,1): bx(S,cx+r[0]*s*(w/2+.1+w*.24),y,y+h,cz+r[2]*s*(w/2+.1+w*.24),w*.46,.05,d,shut,.01,1.)
    if on is not None: n=DIR[d][0]; lamp(cx+n[0]*.5,y+h*.5,cz+n[2]*.5,'upwin',on)
def gable(S,x0,x1,z0,z1,y,ym,mat,ov=.4,wall=None,th=.14,trim=None,ax='x'):
    f=(lambda p:[(a,b,c) for a,b,c in p]) if ax=='x' else (lambda p:[(c,b,-a) for a,b,c in p]); 
    zm=(z0+z1)/2; dy=(ym-y)/((z1-z0)/2)*ov; X0,X1=x0-ov,x1+ov; L=math.hypot((z1-z0)/2+ov,ym-y+dy)
    A=[(X0,y-dy,z1+ov),(X1,y-dy,z1+ov),(X1,ym,zm),(X0,ym,zm)]; B=[(X1,y-dy,z0-ov),(X0,y-dy,z0-ov),(X0,ym,zm),(X1,ym,zm)]; uv=[(0,0),((X1-X0)/2.4,0),((X1-X0)/2.4,L/2.4),(0,L/2.4)]
    for p in(A,B): q=f(p); S.face(q,mat,uv); S.face([(a,b-th,c) for a,b,c in q][::-1],trim or mat,None,2); e=[(a,b-th,c) for a,b,c in q]; S.face([e[0],e[1],q[1],q[0]],trim or mat,None,2); S.face([e[1],e[2],q[2],q[1]],trim or mat,None,2); S.face([e[3],e[0],q[0],q[3]],trim or mat,None,2)
    if wall: S.face(f([(x1,y,z1),(x1,y,z0),(x1,ym-.05,zm)]),wall,None,3); S.face(f([(x0,y,z0),(x0,y,z1),(x0,ym-.05,zm)]),wall,None,3)
def hip(S,x0,x1,z0,z1,y,ym,mat,ov=.4,flare=0,trim=None):
    cx,cz=(x0+x1)/2,(z0+z1)/2; k=[(1+0,0),(.55,.42-flare),(.03,1)]; hx,hz=(x1-x0)/2+ov,(z1-z0)/2+ov
    q=lambda sx,sz,r,t:(cx+sx*r*hx,y+t*(ym-y),cz+sz*r*hz)
    for (r0,h0),(r1,h1) in zip(k,k[1:]):
        for a,b in(((-1,1),(1,1)),((1,1),(1,-1)),((1,-1),(-1,-1)),((-1,-1),(-1,1))): w=hx if a[1]==b[1] else hz; S.face([q(*a,r0,h0),q(*b,r0,h0),q(*b,r1,h1),q(*a,r1,h1)],mat,[(-w*r0/1.2,h0*3),(w*r0/1.2,h0*3),(w*r1/1.2,h1*3),(-w*r1/1.2,h1*3)])
    S.face([q(-1,1,1,0),q(-1,-1,1,0),q(1,-1,1,0),q(1,1,1,0)],trim or mat,None,2)
def onion(S,c,r,mat,seg=20,tall=1.35,tip='goldtile'):
    S.lathe(c,[(r*.86,0),(r,.28*r),(r*1.03,.55*r),(r*.9,.9*r),(r*.55,1.25*r*tall/1.35),(r*.2,1.62*r*tall/1.35),(.04*r,2.0*r*tall/1.35)],mat,seg,2.); S.lathe((c[0],c[1]+1.9*r*tall/1.35,c[2]),[(.05*r,0),(.13*r,.12*r),(.05*r,.25*r),(.1*r,.34*r),(0,.7*r)],tip,8)
def dome(S,c,r,mat,seg=20,h=1.): S.lathe(c,[(r*math.cos(i*PI/14),r*h*math.sin(i*PI/14)) for i in range(7)]+[(0,r*h)],mat,seg,2.)
def arch(S,cx,cz,w,h,t,d,mat,top=.8,seg=10,point=0,sc=2.,rise=None):    # wall slab with an arched hole, w=opening
    n,r=DIR[d]; R=w/2; ri=rise or R*(1.25 if point else 1); yb=h-ri; P=lambda a,b,k:(cx+r[0]*a+n[0]*k,b,cz+r[2]*a+n[2]*k); H=h+top; W2=w/2+top
    pts=[(-R*math.cos(i*PI/seg),yb+ri*(math.sin(i*PI/seg)**(1.25 if point else 1))) for i in range(seg+1)]
    for k,fl in((t/2,0),(-t/2,1)):
        F=[[P(-W2,0,k),P(-R,0,k),P(-R,yb,k),P(-W2,yb,k)],[P(R,0,k),P(W2,0,k),P(W2,yb,k),P(R,yb,k)]]
        for (a,b),(c,e) in zip(pts,pts[1:]): F.append([P(a,b,k),P(c,e,k),P(c if abs(c)<R-.001 else math.copysign(W2,c),H,k),P(a if abs(a)<R-.001 else math.copysign(W2,a),H,k)])
        F.append([P(-W2,yb,k),P(-R,yb,k),P(-W2,H,k)]); F.append([P(R,yb,k),P(W2,yb,k),P(W2,H,k)])
        for f in F: S.face(f[::-1] if fl else f,mat,None,sc)
    for (a,b),(c,e) in zip([(-R,0)]+pts,pts+[(R,0)]): 
        if (a,b)!=(c,e): S.face([P(a,b,-t/2),P(c,e,-t/2),P(c,e,t/2),P(a,b,t/2)][::-1],mat,None,sc)
    S.face([P(W2,0,t/2),P(W2,0,-t/2),P(W2,H,-t/2),P(W2,H,t/2)],mat,None,sc); S.face([P(-W2,0,-t/2),P(-W2,0,t/2),P(-W2,H,t/2),P(-W2,H,-t/2)],mat,None,sc); S.face([P(-W2,H,t/2),P(W2,H,t/2),P(W2,H,-t/2),P(-W2,H,-t/2)],mat,None,sc)
def col(S,x,z,y,h,r,mat,cap=None,seg=14): S.lathe((x,y,z),[(r*1.35,0),(r*1.35,.18),(r*1.05,.3),(r,.5),(r*.88,h-.5),(r*1.2,h-.3),(r*1.4,h-.14),(r*1.4,h),(0,h)],mat,seg)
def stairs(S,x0,x1,y0,y1,z0,z1,n,mat,sc=2.):   # rises from z0 (front) to z1 (back, smaller z)
    for i in range(n): a=z0+(z1-z0)*i/n; S.box(x0,x1,y0-.3,y0+(y1-y0)*(i+1)/n,min(a,z1),max(a,z1) if i==0 else a,mat,sc,'d')
def tier(S,n,b,t,H,mat,trim=None,sc=3.,y=0):   # stepped pyramid; returns platform list
    out=[]
    for i in range(n): r=b+(t-b)*i/max(1,n-1); a,c=y+H*i/n,y+H*(i+1)/n; S.box(-r,r,a-(1.5 if i==0 else 0),c,-r,r,mat,sc,'d'); trim and S.box(-r-.12,r+.12,c-.34,c-.02,-r-.12,r+.12,trim,sc); out.append([0,0,r,r,c,c])
    return out
def rounded(S,c,rx,ry,rz,mat,seed=1,n=14,m=8,j=.12,sc=2.):
    q=random.Random(seed); o=[q.uniform(0,6) for _ in range(4)]; P=[]
    for v in range(m+1): 
        t=v/m*PI; P.append([(c[0]+math.sin(t)*math.cos(a)*rx*(1+j*math.sin(a*2+o[0]+t*2)+j*.7*math.sin(a*3+o[1])),c[1]+math.cos(t)*ry*(1+j*math.sin(a*2+o[2])),c[2]+math.sin(t)*math.sin(a)*rz*(1+j*math.sin(a*3+o[3]-t))) for a in [i/n*2*PI for i in range(n)]])
    for v in range(m):
        for i in range(n): k=(i+1)%n; p=[P[v+1][i],P[v][i],P[v][k],P[v+1][k]]; S.face(p if 0<v<m-1 else ([p[0],p[1],p[3]] if v==0 else [p[0],p[1],p[2]]),mat,None,sc)
def tube(S,pts,rs,mat,seg=8,sc=1.5):
    P=[Vector(p) for p in pts]; fr=[]; u=None
    for i,p in enumerate(P):
        d=(P[min(i+1,len(P)-1)]-P[max(i-1,0)]).normalized(); u=(d.cross(Vector((0,1,0)) if abs(d.y)<.95 else Vector((1,0,0))) if u is None else (u-d*u.dot(d))).normalized(); w=d.cross(u); fr.append([p+(u*math.cos(a)+w*math.sin(a))*rs[i] for a in [k/seg*2*PI for k in range(seg)]])
    L=0
    for i in range(len(P)-1):
        l=(P[i+1]-P[i]).length
        for k in range(seg): j=(k+1)%seg; S.face([fr[i][k],fr[i][j],fr[i+1][j],fr[i+1][k]],mat,[(k/seg*2,L/sc),((k+1)/seg*2,L/sc),((k+1)/seg*2,(L+l)/sc),(k/seg*2,(L+l)/sc)])
        L+=l
    S.face(fr[-1],mat,None,1); S.face(fr[0][::-1],mat,None,1)
def cloth(S,pts,mat): S.face(pts,mat,[(0,0),(1,0),(1,1),(0,1)][:len(pts)]); S.face(pts[::-1],mat,[(0,0),(1,0),(1,1),(0,1)][:len(pts)])
def room(S,w,d,h,wall,floor,ceil,sc=3.):   # seen from inside
    x,z=w/2,d/2; S.face([(-x,0,z),(x,0,z),(x,0,-z),(-x,0,-z)],floor,None,sc); S.face([(-x,h,-z),(x,h,-z),(x,h,z),(-x,h,z)],ceil,None,sc)
    for a,b in(((-x,-z),(x,-z)),((x,-z),(x,z)),((x,z),(-x,z)),((-x,z),(-x,-z))): S.face([(a[0],0,a[1]),(b[0],0,b[1]),(b[0],h,b[1]),(a[0],h,a[1])],wall,None,sc)
def walls(w,d,h=9): return [['box',0,-d/2-1,w/2+1,1,h],['box',0,d/2+1,w/2+1,1,h],['box',-w/2-1,0,1,d/2+1,h],['box',w/2+1,0,1,d/2+1,h]]
def flame(S,x,y,z,s=1.): S.lathe((x,y,z),[(.02*s,0),(.2*s,.16*s),(.17*s,.4*s),(.07*s,.72*s),(0,1.*s)],'fire',8); lamp(x,y+.6*s,z,'fire',-1)
def grid(S,w,d,h,floors,cols,wmat,trim,shut=None,y0=.9,ww=.95,wh=1.35,sides=True,doorat=(),z1=None,cz=0,on0=.56):
    for f in range(floors):
        y=f*h/floors+y0
        for i in range(cols):
            x=-w/2+w*(i+.5)/cols
            if not(f==0 and i in doorat): win(S,x,y,cz+d/2,ww,wh,0,wmat,trim,True,shut,on0+.012*((i*7+f*3)%6) if (i+f)%2==0 else None)
            win(S,x,y,cz-d/2,ww,wh,2,wmat,trim,True,shut)
        if sides:
            for k in range(max(1,int(d/3))): zz=cz-d/2+d*(k+.5)/max(1,int(d/3)); win(S,w/2,y,zz,ww,wh,1,wmat,trim,True,shut); win(S,-w/2,y,zz,ww,wh,3,wmat,trim,True,shut)
def finish(out,smp=10):
    bpy.ops.wm.read_factory_settings(use_empty=True); O=[(s.build(bev),ao) for s,ao,bev in objs]; sc=bpy.context.scene; sc.render.engine='CYCLES'; sc.cycles.device='CPU'; sc.cycles.samples=smp; sc.world=bpy.data.worlds.new('w'); sc.world.light_settings.distance=2.2; sc.render.bake.margin=5
    for o,_ in O: o.hide_render=True
    for o,sz in O:
        kit[o.name]['tris']=len(o.data.polygons)
        if not sz: continue
        o.hide_render=False; bpy.ops.object.select_all(action='DESELECT'); o.select_set(True); bpy.context.view_layer.objects.active=o; o.data.uv_layers.new(name='AO'); o.data.uv_layers.active=o.data.uv_layers['AO']; bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=1.15,island_margin=.0015,area_weight=.3); bpy.ops.object.mode_set(mode='OBJECT'); im=bpy.data.images.new('ao_'+o.name,sz,sz)
        for m in o.data.materials: m.use_nodes=True; nt=m.node_tree; nd=nt.nodes.get('bk') or nt.nodes.new('ShaderNodeTexImage'); nd.name='bk'; nd.image=im; nt.nodes.active=nd
        bpy.ops.object.bake(type='AO'); f='/tmp/k_'+o.name+'.png'; im.filepath_raw=f; im.file_format='PNG'; im.save(); o.data.uv_layers.active=o.data.uv_layers['UVMap']; o.data.uv_layers['UVMap'].active_render=True; o.hide_render=True
        x=cv2.imread(f,0); x=cv2.GaussianBlur(cv2.bilateralFilter(cv2.medianBlur(x,5),9,70,5),(0,0),1.); cv2.imwrite(W+'ao_'+o.name.lower()+'.jpg',x,[1,84]); os.remove(f)
    for m in bpy.data.materials:
        if m.use_nodes and m.node_tree.nodes.get('bk'): m.node_tree.nodes.remove(m.node_tree.nodes['bk'])
    for o,_ in O: o.hide_render=False
    bpy.ops.object.select_all(action='SELECT'); bpy.ops.export_scene.gltf(filepath=W+out+'.glb',export_format='GLB',export_image_format='NONE',export_yup=True); json.dump(kit,open(W+out+'.json','w')); print('KIT',out,len(kit),'biggest',sorted(((v.get('tris'),k) for k,v in kit.items()),reverse=True)[:4],flush=True)
