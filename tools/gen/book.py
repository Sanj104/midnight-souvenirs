import bpy,math,sys,os,mathutils
W='/home/claude/MidnightSouvenirs/world/'; bpy.ops.wm.read_factory_settings(use_empty=True); S=bpy.context.scene; D=bpy.data; V=mathutils.Vector
def mat(n,col=(.8,.8,.8,1),r=.5,m=0,img=None,bump=None):
    a=D.materials.new(n); a.use_nodes=True; t=a.node_tree; b=t.nodes['Principled BSDF']; b.inputs['Base Color'].default_value=col; b.inputs['Roughness'].default_value=r; b.inputs['Metallic'].default_value=m
    if img:
        i=t.nodes.new('ShaderNodeTexImage'); i.image=D.images.load(img); t.links.new(i.outputs[0],b.inputs['Base Color'])
    if bump:
        n1=t.nodes.new('ShaderNodeTexNoise'); n1.inputs['Scale'].default_value=bump[0]; n1.inputs['Detail'].default_value=6; bu=t.nodes.new('ShaderNodeBump'); bu.inputs['Strength'].default_value=bump[1]; bu.inputs['Distance'].default_value=.01; t.links.new(n1.outputs[0],bu.inputs['Height']); t.links.new(bu.outputs[0],b.inputs['Normal'])
    return a
plank=W+'planks.jpg' if os.path.exists(W+'planks.jpg') else W+'planks.png'
desk=mat('desk',r=.35,img=plank,bump=(60,.15)); t=desk.node_tree; b=t.nodes['Principled BSDF']; h=t.nodes.new('ShaderNodeHueSaturation'); h.inputs['Value'].default_value=.32; src=b.inputs['Base Color'].links[0].from_socket; t.links.new(src,h.inputs['Color']); t.links.new(h.outputs[0],b.inputs['Base Color'])
LE=(.17,.045,.03,1); leather=mat('leather',LE,.48,bump=(90,.6))
front=leather.copy(); t=front.node_tree; b=t.nodes['Principled BSDF']; i=t.nodes.new('ShaderNodeTexImage'); i.image=D.images.load('/home/claude/gen/gold.png'); i.image.colorspace_settings.name='Non-Color'
r=t.nodes.new('ShaderNodeMix'); r.data_type='RGBA'; r.inputs[6].default_value=LE; r.inputs[7].default_value=(.95,.62,.2,1); t.links.new(i.outputs[0],r.inputs[0]); t.links.new(r.outputs[2],b.inputs['Base Color']); mm=t.nodes.new('ShaderNodeMapRange'); mm.inputs[4].default_value=.45; t.links.new(i.outputs[0],mm.inputs[0]); t.links.new(mm.outputs[0],b.inputs['Metallic']); q=t.nodes.new('ShaderNodeMapRange'); q.inputs[3].default_value=.5; q.inputs[4].default_value=.25; t.links.new(i.outputs[0],q.inputs[0]); t.links.new(q.outputs[0],b.inputs['Roughness'])
paper=mat('edge',(.82,.72,.54,1),.9,bump=(300,.5)); page=mat('page',r=.75,img='/home/claude/gen/page.jpg'); gold=mat('gold',(.9,.6,.22,1),.25,1)
def obj(n,v,f,uv,m):
    me=D.meshes.new(n); me.from_pydata(v,[],f); me.materials.append(m); u=me.uv_layers.new()
    if uv:
        for p in me.polygons:
            for li,vi in zip(p.loop_indices,p.vertices): u.data[li].uv=uv[vi]
    o=D.objects.new(n,me); S.collection.objects.link(o); return o
def box(n,x0,x1,y0,y1,z0,z1,m,bev=.02):
    v=[(x,y,z) for z in(z0,z1) for x,y in((x0,y0),(x1,y0),(x1,y1),(x0,y1))]; o=obj(n,v,[(3,2,1,0),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)],None,m); q=o.modifiers.new('b','BEVEL'); q.width=bev; q.segments=3; return o
PW,PH=3.2,1.8
def top(n,s,z):
    N=40; v=[];u=[];f=[]
    for i in range(N+1):
        k=i/N; h=z-.09*math.exp(-k/.05)-.02*k+.008*math.sin(k*7)
        for y in(-PH,PH): v.append((s*k*PW,y,h)); u.append((.5+s*k*.5,0 if y<0 else 1))
    for i in range(N): a=[2*i,2*i+2,2*i+3,2*i+1]; f.append(a if s>0 else a[::-1])
    o=obj(n,v,f,u,page)
    for p in o.data.polygons: p.use_smooth=True
    return o
obj('desk',[(-14,-10,0),(14,-10,0),(14,12,0),(-14,12,0)],[(0,1,2,3)],[(0,0),(3.2,0),(3.2,2.6),(0,2.6)],desk)
Z=.33; box('back',-.02,PW+.12,-PH-.12,PH+.12,0,.05,leather); box('bR',.02,PW,-PH,PH,.05,Z-.1,paper,.01); top('R',1,Z)
piv=D.objects.new('piv',None); piv.location=(0,0,Z+.01); S.collection.objects.link(piv)
def kid(o): o.parent=piv; o.matrix_parent_inverse=mathutils.Matrix.Translation((0,0,-Z-.01)); return o
kid(box('cL',-PW-.12,.02,-PH-.12,PH+.12,0,.05,leather)); kid(box('bL',-PW,-.02,-PH,PH,.05,Z-.1,paper,.01)); kid(top('L',-1,Z))
kid(obj('emb',[(-PW-.09,-PH-.09,-.003),(-.03,-PH-.09,-.003),(-.03,PH+.09,-.003),(-PW-.09,PH+.09,-.003)],[(3,2,1,0)],[(1,0),(0,0),(0,1),(1,1)],front))
bpy.ops.import_scene.gltf(filepath=W+'kit_items.glb')
C={'cream':mat('cream',(.85,.8,.68,1),.6),'iron':mat('iron',(.06,.06,.08,1),.4,.8),'fruitr':mat('red',(.6,.04,.03,1),.4),'bluecloth':mat('blue',(.04,.16,.45,1),.5),'shellp':mat('shell',(.85,.5,.42,1),.3),'redcloth':mat('rc',(.55,.1,.06,1),.7),'woodl':mat('wl',(.35,.18,.08,1),.5),'darkwood':mat('dw',(.1,.05,.03,1),.4)}
names=[o.name for o in S.objects if o.type=='MESH' and o.name.startswith(('i_','w_'))]; print('ITEMS',names)
P={'i_compass':((4.6,1.2),1.5),'i_shell':((-4.6,-1.3),1.4),'i_ticket':((4.6,-1.3),1.5),'i_watch':((-4.7,1.3),1.4)}
for n in names:
    o=D.objects[n]
    if n not in P: D.objects.remove(o); continue
    o.parent=None; d=o.dimensions; bpy.context.view_layer.update(); L=max(o.dimensions); M=o.matrix_world.copy(); M.translation=(0,0,0); R=mathutils.Matrix.Identity(4)
    if o.dimensions.z>min(o.dimensions)*1.5: R=mathutils.Matrix.Rotation(-math.pi/2,4,'X' if o.dimensions.y<=o.dimensions.x else 'Y')
    Q=mathutils.Matrix.Rotation(.45,4,'Z')@R@mathutils.Matrix.Scale(P[n][1]/L,4)@M; c=[Q@V(k) for k in o.bound_box]; z0=min(k.z for k in c); mx=sum((k.x for k in c))/8; my=sum((k.y for k in c))/8
    o.matrix_world=mathutils.Matrix.Translation((P[n][0][0]-mx,P[n][0][1]-my,-z0))@Q
    for j,m in enumerate(o.data.materials): o.data.materials[j]=C.get(m.name.split('.')[0],gold)
def light(n,loc,e,c,sz):
    L=D.lights.new(n,'AREA'); L.energy=e; L.color=c; L.size=sz; o=D.objects.new(n,L); o.location=loc; o.rotation_euler=(-V(loc)).to_track_quat('-Z','Y').to_euler(); S.collection.objects.link(o)
light('lamp',(-5.5,4.5,5),620,(1,.7,.4),1.2); light('moon',(6,3,7),260,(.5,.66,1),3); light('fill',(0,-7,7),260,(1,.88,.74),4)
S.world=D.worlds.new('w'); S.world.use_nodes=True; S.world.node_tree.nodes['Background'].inputs[0].default_value=(.03,.035,.06,1)
cam=D.objects.new('cam',D.cameras.new('cam')); S.collection.objects.link(cam); S.camera=cam; cam.data.lens=50
S.render.engine='CYCLES'; S.cycles.samples=10; S.cycles.use_denoising=True; S.cycles.max_bounces=3; S.render.resolution_x=1280; S.render.resolution_y=720; S.view_settings.view_transform='Standard'; S.render.image_settings.file_format='JPEG'; S.render.image_settings.quality=88; S.render.use_persistent_data=True
F=40; ss=lambda a,b,x:(lambda k:k*k*(3-2*k))(min(1,max(0,(x-a)/(b-a)))); hh=6.4/(36/50)
os.makedirs('/tmp/bk',exist_ok=True)
for i in ([int(x) for x in sys.argv[1].split(',')] if len(sys.argv)>1 else range(F)):
    if len(sys.argv)<2 and os.path.exists(f'/tmp/bk/done{i}'): continue
    k=i/(F-1); piv.rotation_euler=(0,math.pi*(1-ss(.16,.62,k)),0); z=ss(.55,1,k)
    c0=V((1.6-1.6*ss(.1,.55,k),-7.6+.6*ss(0,.4,k),7.4)); t0=V((1.6*(1-ss(.1,.55,k)),0,.2)); p=c0.lerp(V((0,-.001,hh*.985+Z)),z); q=t0.lerp(V((0,0,Z)),z); cam.location=p; cam.rotation_euler=(q-p).to_track_quat('-Z','Y').to_euler()
    S.render.filepath=f'/tmp/bk/{i:03d}.jpg'; bpy.ops.render.render(write_still=True)
