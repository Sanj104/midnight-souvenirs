extends Node3D
## Maldives as one continuous 3D place: hotel, balcony, garden, cafe, shops, beach, bridge, lighthouse.
## The time of day follows how far you have walked, so light never jumps.
const Hero3 := preload("res://scripts/hero3d.gd")
const Look := preload("res://scripts/look.gd")
const Hud := preload("res://scripts/hud2d.gd")
const W := "res://world/"
const SEA := -1.9
const NAMES := [[-6, "Hotel Tide"], [10.3, "The Balcony"], [18, "Garden Path"], [34.6, "The Blue Shell Cafe"], [47.6, "Lantern Street"], [72, "Coral Beach"], [91, "The Long Bridge"], [122, "The Old Lighthouse"]]
# time: sky top, horizon, sun colour, sun power, ambient, ambient power, fog, cloud light, cloud shade
const DAY := [
	[0.00, "2a62ab", "a9cbe0", "fff1dc", 1.30, "a4bcdc", 0.62, "b4cbd8", "ffffff", "93a9c4"],
	[0.30, "3a69a8", "ecd2ac", "ffd49a", 1.28, "aeb4cc", 0.60, "e2cdae", "fff1d8", "9d9fb4"],
	[0.52, "4a4fa6", "ff9a63", "ff9e5e", 1.05, "a58ccb", 0.56, "f7a27e", "ffc79a", "8b6bb0"],
	[0.68, "27306f", "c46a8f", "b98ad6", 0.46, "6a6fc0", 0.55, "7a5c9a", "b98bb8", "4d4a86"],
	[0.84, "0d1a4a", "2b4a97", "8fb0ff", 0.50, "4c62b8", 0.52, "27407f", "6f8fd0", "24346e"],
	[1.00, "070f33", "1f3f8c", "9cc0ff", 0.62, "4a66c2", 0.52, "1d3878", "6a92dc", "1c2c62"]]
const SHOTS := [[-6, 8.6, 1.75, 1.45], [9, 8.8, 1.75, 1.45], [14, 12.2, 2.7, 1.9], [24, 12.6, 2.6, 2.1], [40, 12.4, 2.5, 2.2], [60, 13.2, 2.6, 2.4], [74, 13.4, 3.0, 1.9], [96, 13.8, 2.9, 1.7], [116, 15.0, 3.0, 2.4], [124, 20.0, 3.4, 4.2], [131, 25.0, 3.6, 6.2], [140, 25.0, 3.6, 6.2]]
const QUESTS := {
	"cook": {"npc": "npc_cook", "who": "Lila", "gift": "shell", "item": "lemons", "spots": [20.8, 25.6, 32.6], "ask": "My lemons rolled off down the garden path! Bring me 3 and I'll give you something special.", "wait": "Three lemons, back along the garden path. I can't bake without them!", "done": "You're a star! Take this seashell. The old sailors say it sings at midnight.", "after": "Watch the sea tonight. It has been restless."},
	"shop": {"npc": "npc_shop", "who": "Maren", "gift": "coral", "item": "lanterns", "spots": [49.6, 60.2, 70.0], "ask": "The street lamps won't wake up tonight. Light my 3 paper lanterns along the street?", "wait": "Three lanterns, all here on this street.", "done": "Look how it glows! This coral is yours. It shines when danger is near.", "after": "Mind the lighthouse. Nobody has lit it for years."},
	"fish": {"npc": "npc_fish", "who": "Old Tam", "gift": "net", "item": "floats", "spots": [76.0, 80.8, 88.6], "ask": "Lost 3 floats off my net on this beach. Young eyes, help an old man?", "wait": "Three floats, somewhere on the sand.", "done": "Good as new. Take the net. It once held something... much bigger than a fish.", "after": "If the water glows, don't look down."}}
var info: Dictionary
var hero: Node3D
var hud: CanvasLayer
var cam: Camera3D
var env: Environment
var sun: DirectionalLight3D
var sky: ShaderMaterial
var sea: ShaderMaterial
var mats: Array[ShaderMaterial] = []
var glows := []              # [material, time it lights up, strength]
var lamp_img: Image
var lamp_tex: ImageTexture
var lamps := []
var clouds := []
var boats := []
var birds := []
var npcs := {}
var items := {}
var found := {}
var state := {}
var ruins: Node3D
var ruin_mat := []
var x := 0.4
var y := 1.6
var vx := 0.0
var vy := 0.0
var t := 0.0
var tod := 0.0
var tod_goal := 0.0
var far := 0.0               # furthest point reached
var place := ""
var busy := true
var ending := 0.0
var cam_at := Vector3.ZERO
var look_at_ := Vector3.ZERO
var auto := {}
var keys := {}
var amb := {}
var music2: AudioStreamPlayer
var steps := {}
var foot := 0
var beam: MeshInstance3D
var stone_glow := 0.0
var extra_cam := Vector3.ZERO
var tree_leaves := []
var motes: CPUParticles3D
var prints := []

const COMMON := "
uniform sampler2D lamps : filter_nearest, repeat_disable;
uniform float night = 0.;
uniform float midnight = 0.;
vec3 lampglow(vec3 w, vec3 n){
	vec3 s = vec3(0.);
	for(int i=0;i<14;i++){
		vec4 p = texelFetch(lamps, ivec2(i,0), 0); vec4 c = texelFetch(lamps, ivec2(i,1), 0);
		if(c.a < .01) break;
		vec3 d = p.xyz - w; float l = length(d); float f = clamp(1. - l/p.w, 0., 1.); f *= f;
		float nl = clamp(dot(n, d/max(l,.001))*.6+.45, 0., 1.);
		s += c.rgb * c.a * f * (.35+.65*nl);
	}
	return s;
}
"
const LIGHT := "
void light(){
	DIFFUSE_LIGHT += max(dot(NORMAL, LIGHT), 0.) * ATTENUATION * LIGHT_COLOR * .3183;
}
"

func _ready() -> void:
	info = JSON.parse_string(FileAccess.get_file_as_string(W + "island.json"))
	lamp_img = Image.create(14, 2, false, Image.FORMAT_RGBAF)
	lamp_tex = ImageTexture.create_from_image(lamp_img)
	make_light()
	make_world()
	make_sea()
	make_plants()
	make_sky_things()
	make_people()
	make_sound()
	cam = Camera3D.new()
	cam.fov = 33
	cam.near = 0.3
	cam.far = 900
	add_child(cam)
	cam.make_current()
	hud = Hud.new()
	hud.explore = true
	hud.vignette = 0.16
	add_child(hud)
	for q in QUESTS:
		state[q] = 2 if Game.data.get("w_" + QUESTS[q].gift, false) else 0
		found[q] = 0
	camera(1.0, true)
	paint_time()
	start()

func start() -> void:
	hud.title("MALDIVES", "One island. One long, golden day.", 3.4)
	await get_tree().create_timer(2.4).timeout
	busy = false
	set_goal()

func set_goal() -> void:
	var n := 0
	for q in state:
		n += int(state[q] == 2)
	hud.goal = "Explore the island and meet its people     Souvenirs %d / 3" % n if n < 3 else "Cross the bridge to the old lighthouse"
	for q in state:
		if state[q] == 1:
			hud.goal = "Find %s's %s     %d / 3" % [QUESTS[q].who, QUESTS[q].item, found[q]]

# ------------------------------------------------------------ building the world

func shader(code: String) -> Shader:
	return Look.shader(code)

var paint_shader: Shader
var glow_shader: Shader
var people_shader: Shader
var outline: ShaderMaterial

func make_light() -> void:
	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.fog_enabled = true
	env.fog_density = 0.0032
	env.fog_sky_affect = 0
	env.glow_enabled = true
	env.glow_intensity = 0.55
	env.glow_bloom = 0.04
	env.glow_hdr_threshold = 1.0
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 2.2
	env.tonemap_exposure = 1.12
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.12
	env.adjustment_contrast = 1.04
	sky = ShaderMaterial.new()
	sky.shader = shader("
shader_type sky;
uniform vec3 top : source_color; uniform vec3 hor : source_color; uniform vec3 glowc : source_color; uniform float night = 0.; uniform float dusk = 0.; uniform float moony = .2; uniform float suny = .1;
float h(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
float n(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y); }
void sky(){
	vec2 u = EYEDIR.xy/max(-EYEDIR.z,.05); float y = clamp(u.y*1.9,0.,1.);
	vec3 c = mix(hor, top, pow(y,.62));
	vec2 so = vec2(.16,suny); float ds=length(u-so); c += glowc*(exp(-ds*4.5)*.55*dusk); c = mix(c, vec3(1.25,1.05,.72), (1.-smoothstep(.040,.043,ds))*dusk*step(-.005,u.y));
	vec2 mo = vec2(-.09,moony); float dm=length(u-mo); float cr = n((u-mo)*46.)*.55+n((u-mo)*110.)*.45; float disc=(1.-smoothstep(.083,.0855,dm))*step(.0,u.y);
	c += vec3(.45,.62,1.)*exp(-dm*7.)*.55*night; 
	vec2 g=floor(u*150.); float s=step(.984,h(g))*smoothstep(.45,.05,length(fract(u*150.)-.5)); c += s*night*(.35+.65*h(g+3.))*(.6+.4*sin(TIME*2.+h(g)*60.))*vec3(.85,.93,1.);
	float mw = exp(-pow((u.y-.62-u.x*.55)*4.2,2.))*n(u*9.)*n(u*23.+4.); c += mw*night*vec3(.12,.14,.26);
	c = mix(c, vec3(.86,.93,1.05)*(.62+.5*cr)*1.08, disc*night);
	COLOR = c;
}")
	var s := Sky.new()
	s.sky_material = sky
	s.radiance_size = Sky.RADIANCE_SIZE_32
	env.sky = s
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_max_distance = 42
	sun.shadow_blur = 0.7
	sun.shadow_bias = 0.04
	add_child(sun)
	paint_shader = shader("shader_type spatial;\nrender_mode specular_disabled;\n" + COMMON + "
uniform sampler2D tex : source_color, repeat_enable, filter_linear_mipmap_anisotropic; uniform sampler2D ao : repeat_disable, filter_linear_mipmap; uniform vec3 tint : source_color = vec3(1.); uniform float useao = 0.; uniform float wet = 0.; uniform float lit = 0.; uniform float low = 0.; uniform float bumpy = .016; varying vec3 w;
void vertex(){ VERTEX.y = mix(VERTEX.y, -1.9+(VERTEX.y+1.9)*.24, low); w = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){
	vec3 a = texture(tex, UV).rgb * tint; float o = mix(1., texture(ao, UV2).r, useao); a *= mix(vec3(.50,.52,.68), vec3(1.), smoothstep(.12,.95,o));
	vec3 nw = (INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz; AO = (.62+.38*(nw.y*.5+.5))*mix(.6,1.,o); ALBEDO = a; ROUGHNESS = 1.;
	float lumi = dot(a, vec3(.3,.5,.2)); float near = 1.-smoothstep(9., 34., -VERTEX.z); if(near > 0.){ vec3 px = dFdx(VERTEX), py = dFdy(VERTEX); float hx = dFdx(lumi), hy = dFdy(lumi); vec3 r1 = cross(py, NORMAL), r2 = cross(NORMAL, px); float det = dot(px, r1); vec3 gg = sign(det)*(hx*r1 + hy*r2); NORMAL = normalize(abs(det)*NORMAL - clamp(bumpy,0.,.1)*near*gg); }
	vec3 L = lampglow(w, nw); EMISSION = a*L + a*lit;
	if(wet>0. && nw.y>.7){ vec3 r = lampglow(w+vec3(0.,.0,-1.1), vec3(0.,1.,0.)); EMISSION += r*wet*.16*smoothstep(.45,.75,fract(sin(dot(floor(w.xz*3.),vec2(12.9,78.2)))*43758.5)*.4+a.r*.8); }
}" + LIGHT)
	glow_shader = shader("shader_type spatial;\nrender_mode specular_disabled;\n" + COMMON + "
uniform sampler2D tex : source_color, repeat_enable, filter_linear_mipmap; uniform vec3 tint : source_color = vec3(1.); uniform vec3 warm : source_color = vec3(1.,.72,.36); uniform float on = 0.; varying vec3 w;
void vertex(){ w = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){ vec3 a = texture(tex, UV).rgb*tint; ALBEDO = a; ROUGHNESS = 1.; vec3 nw = (INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz; EMISSION = a*lampglow(w,nw)*.6 + (a*.9+.18)*warm*on; }" + LIGHT)
	make_shaders_only()

func make_shaders_only() -> void:
	people_shader = shader("shader_type spatial;\nrender_mode specular_disabled, cull_disabled;\n" + COMMON + "
uniform float aura = 0.; varying vec3 w;
void vertex(){ w = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){ vec3 a = pow(COLOR.rgb, vec3(1.45)); ALBEDO = a; ROUGHNESS=1.; vec3 nw=(INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz; float rim = smoothstep(.62,.72,1.-clamp(dot(NORMAL,VIEW),0.,1.))*.4; EMISSION = a*lampglow(w,nw)*1.05 + rim*(mix(vec3(.10,.10,.08),vec3(.16,.30,.62),night) + aura*vec3(.2,.9,1.3))*smoothstep(-.4,.7,nw.y+.3) + a*(.06+.22*night); }" + Hero3.SKIN_LIGHT)
	outline = ShaderMaterial.new()
	outline.shader = shader("shader_type spatial;\nrender_mode unshaded, cull_front, shadows_disabled;\nvoid vertex(){ VERTEX += NORMAL*.0052; }\nvoid fragment(){ ALBEDO = COLOR.rgb*.16+vec3(.012,.01,.03); }")

var was_night := -1.0
var was_end := -1.0

func keep(m: ShaderMaterial) -> ShaderMaterial:
	m.set_shader_parameter("night", maxf(was_night, 0.0))
	m.set_shader_parameter("midnight", maxf(was_end, 0.0))
	m.set_shader_parameter("lamps", lamp_tex)
	mats.append(m)
	return m

func tex(n: String) -> Texture2D:
	return Look.tex(n)

func make_world() -> void:
	var plain := ImageTexture.create_from_image(Image.create_from_data(1, 1, false, Image.FORMAT_RGB8, PackedByteArray([255, 255, 255])))
	# material name: texture, tint
	var look := {"pave": ["pave", "f3e6e2"], "stone": ["plaster", "c9c3b6"], "wallblue": ["plaster", "a9d3ea"], "wallcoral": ["plaster", "f6a48c"], "wallmint": ["plaster", "a8dfc6"], "wallsun": ["plaster", "ffd98c"], "woodd": ["planks", "8f6650"], "woodl": ["planks", "ffd9a0"],
		"iron": ["", "3a4152"], "gold": ["", "e0b04c"], "terracotta": ["plaster", "d97a50"], "soil": ["sand", "6b4a34"], "cream": ["plaster", "fffaf0"], "curtain": ["", "f7f4ff"], "sheet": ["", "fbfaf6"], "quilt": ["awning", "ffffff"], "suitcase": ["planks", "c96a3a"],
		"bluecloth": ["", "3f86d4"], "redcloth": ["", "e4604e"], "greencloth": ["", "45a985"], "purplecloth": ["", "8763c4"], "bluepaint": ["plaster", "3f7fc6"], "rope": ["", "d8b679"], "fruitr": ["", "e2483d"], "fruito": ["", "ff9a35"], "fruity": ["", "ffd84a"], "fruitg": ["", "8ccc4a"], "fruitp": ["", "8a4fa8"], "hill": ["grass", "9fc7c9"], "ruin": ["rock", "8fb6d6"]}
	var scene: Node3D = load(W + "island.glb").instantiate()
	add_child(scene)
	for m in scene.find_children("*", "MeshInstance3D", true, false):
		var sec := String(m.name).to_lower()
		var ao: Texture2D = tex("ao_" + sec)
		for i in m.mesh.get_surface_count():
			var n: String = m.mesh.surface_get_material(i).resource_name
			var glowing: Array = {"lampglass": ["", "ffe9b8", 2.6], "shade": ["", "ffe3b0", 1.0], "nightwin": ["win_lamp", "cfdcf2", 1.35], "win_cafe": ["win_cafe", "ffffff", 1.0], "win_craft": ["win_craft", "ffffff", 1.0], "win_book": ["win_book", "ffffff", 1.0], "win_lamp": ["win_lamp", "ffffff", 1.2], "portal": ["", "0c3a50", 1.7], "rune": ["", "0c3a50", 2.2]}.get(n, [])
			var q := ShaderMaterial.new()
			keep(q)
			if n in ["water", "seaview"]:
				q.shader = shader("shader_type spatial;\nrender_mode unshaded;\nuniform vec3 a:source_color; uniform vec3 b:source_color; uniform float view=0.; uniform float night=0.; uniform float midnight=0.; uniform sampler2D lamps;\nvoid fragment(){ float y=1.-UV.y; vec3 s=mix(b,a,smoothstep(.42,1.,y)); vec3 c=mix(mix(a,b,.25)*.62,s,step(.42,y)); c+=step(y,.42)*smoothstep(.93,1.,sin(UV.x*60.+sin(y*90.)*3.+TIME)*sin(y*170.-TIME*2.))*.5; vec3 w=mix(a,b,.55)+.25*smoothstep(.8,1.,sin(UV.x*20.+TIME*2.)*sin(UV.y*22.-TIME*1.6)); ALBEDO=mix(w,c,view); }")
				q.set_shader_parameter("view", float(n == "seaview"))
				windows.append(q)
			elif glowing.size() > 0:
				q.shader = glow_shader
				q.set_shader_parameter("tex", tex(glowing[0]) if glowing[0] != "" else plain)
				q.set_shader_parameter("tint", Color(glowing[1]))
				if n in ["portal", "rune"]:
					q.set_shader_parameter("warm", Color(0.25, 0.95, 1.0))
					ruin_mat.append([q, glowing[2]])
				else:
					glows.append([q, {"hotel": 0.42, "street": 0.5, "bridge": 0.68, "light": 0.66, "far": 0.62}.get(sec, 0.6), glowing[2]])
			else:
				q.shader = paint_shader
				var l: Array = look.get(n, [n, "ffffff"])
				q.set_shader_parameter("tex", tex(l[0]) if l[0] != "" else plain)
				q.set_shader_parameter("tint", Color(l[1]))
				q.set_shader_parameter("low", float(n == "hill"))
				q.set_shader_parameter("wet", 1.0 if n in ["pave", "bridge", "stone"] else 0.0)
				if ao:
					q.set_shader_parameter("ao", ao)
					q.set_shader_parameter("useao", 1.0)
			m.set_surface_override_material(i, q)
		if sec == "ruins":
			ruins = m
			m.position.y = -17
		if sec == "boat":
			for b in info.boats:
				var d: MeshInstance3D = m.duplicate()
				d.position = Vector3(b[0], SEA, b[1])
				d.scale = Vector3.ONE * b[2]
				scene.add_child(d)
				boats.append(d)
			m.hide()
		if sec == "far":
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for l in info.lamps:
		var kind: String = l[3]
		var c: Color = {"lantern": Color(1.0, 0.66, 0.28), "window": Color(1.0, 0.68, 0.34), "room": Color(1, 0.76, 0.46), "upwin": Color(1.0, 0.68, 0.36), "beacon": Color(1, 0.86, 0.6), "farwin": Color(1, 0.7, 0.4)}[kind]
		if kind != "farwin":
			lamps.append({"p": Vector3(l[0], l[1], l[2]), "c": c, "r": {"lantern": 5.6, "window": 4.6, "room": 6.5, "upwin": 3.2, "beacon": 9.0}[kind], "k": {"lantern": 2.1, "window": 1.5, "room": 1.5, "upwin": 0.9, "beacon": 1.6}[kind], "on": float(l[4]) if kind != "room" else -1.0, "s": randf() * 9})
	# strings of bulbs over the street
	var wire := StandardMaterial3D.new()
	wire.albedo_color = Color("2b2f3f")
	wire.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for s in info.strings:
		var last := Vector3.ZERO
		for i in 13:
			var u := i / 12.0
			var p := Vector3(lerpf(s[0], s[3], u), s[1] - 0.75 * 4 * u * (1 - u), s[2])
			if i > 0:
				var c := MeshInstance3D.new()
				var cm := CylinderMesh.new()
				cm.top_radius = 0.012
				cm.bottom_radius = 0.012
				cm.height = p.distance_to(last)
				cm.radial_segments = 5
				c.mesh = cm
				c.material_override = wire
				c.position = (p + last) / 2
				c.rotation.z = (p - last).angle_to(Vector3.UP) * (-1 if p.x > last.x else 1)
				add_child(c)
			if i > 0 and i < 12:
				var b := bulb(p + Vector3(0, -0.1, 0), 0.065, Color("ffe2a4"), s[6] + 0.006 * i, 2.4)
				if i % 3 == 0:
					lamps.append({"p": b.position, "c": Color(1.0, 0.7, 0.36), "r": 3.6, "k": 1.0, "on": s[6] + 0.006 * i, "s": randf() * 9})
			last = p
	beam = MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 0.35
	bm.bottom_radius = 9.0
	bm.height = 90
	bm.radial_segments = 24
	bm.cap_top = false
	bm.cap_bottom = false
	beam.mesh = bm
	var bmt := ShaderMaterial.new()
	bmt.shader = shader("shader_type spatial;\nrender_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;\nuniform float on=0.;\nvoid fragment(){ float e=pow(abs(dot(normalize(NORMAL),normalize(VIEW))),2.2); ALBEDO=vec3(1.,.88,.62)*e*pow(1.-UV.y*2.,1.6)*.42*on; }".replace("UV.y*2.", "clamp(UV.y*2.,0.,1.)"))
	beam.material_override = bmt
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(beam)

var windows := []

func bulb(p: Vector3, r: float, c: Color, on: float, k: float) -> MeshInstance3D:
	var b := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2
	sm.radial_segments = 10
	sm.rings = 6
	b.mesh = sm
	var q := ShaderMaterial.new()
	q.shader = glow_shader
	q.set_shader_parameter("tint", c)
	keep(q)
	b.material_override = q
	b.position = p
	add_child(b)
	glows.append([q, on, k])
	return b

func make_sea() -> void:
	sea = ShaderMaterial.new()
	keep(sea)
	sea.shader = shader("shader_type spatial;\nrender_mode unshaded, shadows_disabled;\n" + COMMON + "
uniform sampler2D bed : repeat_disable, filter_linear; uniform vec3 hor : source_color; uniform vec3 top : source_color; uniform float dusk=0.; uniform float shock=-1.; varying vec3 w;
float h(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
float n(vec2 p){ vec2 i=floor(p),f=fract(p); f=f*f*(3.-2.*f); return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y); }
void vertex(){ w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; float k=smoothstep(-60.,-6.,w.z); VERTEX.y += (sin(w.x*.6+TIME*1.1)*.05+sin(w.z*.8-TIME*1.4+w.x*.2)*.06)*k; }
void fragment(){
	vec2 bu=vec2((w.x+12.)/164.,(w.z+34.)/45.); float ins=step(0.,bu.x)*step(bu.x,1.)*step(0.,bu.y)*step(bu.y,1.); float b=mix(-5.,texture(bed,bu).r*6.-5.,ins*smoothstep(0.,.12,bu.y)); float d=max(-1.9-b,0.);
	vec3 V=normalize(w-CAMERA_POSITION_WORLD); float dist=length(w-CAMERA_POSITION_WORLD);
	vec3 day=mix(vec3(.30,.86,.82),vec3(.05,.52,.74),smoothstep(.0,1.8,d)); day=mix(day,vec3(.02,.24,.58),smoothstep(1.6,3.2,d)); day=mix(day,vec3(.03,.30,.66),smoothstep(30.,140.,dist)*.6);
	vec3 dk=mix(day*vec3(.95,.62,.62),hor*.72,.45); vec3 ng=mix(vec3(.04,.22,.36),vec3(.012,.06,.19),smoothstep(.3,3.,d));
	vec3 c=mix(day,dk,dusk); c=mix(c,ng,night);
	float sc=mix(1.,.35,smoothstep(20.,90.,dist)); vec2 q=w.xz*vec2(.55,1.5)*sc; float a=n(q*1.6+vec2(TIME*.35,TIME*.5)); float e=n(q*3.7-vec2(TIME*.45,-TIME*.3)); float r=a*.6+e*.4;
	float F=pow(1.-clamp(-V.y,0.,1.),4.); c=mix(c,mix(hor,top,.25+.35*r),F*.55);
	c+= smoothstep(.60,.66,r)*mix(mix(vec3(.55,.68,.62),vec3(.9,.45,.2),dusk),vec3(.10,.22,.42),night)*.55;
	float lx=w.x-CAMERA_POSITION_WORLD.x; float gx=(lx/max(CAMERA_POSITION_WORLD.z-w.z,1.)); float sg=exp(-pow((gx-.16)*7.,2.))*dusk*(1.-night); float mg=exp(-pow((gx+.09)*6.5,2.))*night; float gl=smoothstep(.52,.70,n(vec2(w.x*.9*sc,w.z*5.*sc+TIME*1.2))*.55+e*.45);
	c+=gl*(sg*vec3(1.5,.85,.4)+mg*vec3(.75,.95,1.3))*1.1;
	float wave=.10+.09*sin(TIME*.9+w.x*.25)+.05*n(vec2(w.x*1.4,TIME*.5)); float foam=smoothstep(wave+.03,wave-.02,d)*step(.001,ins); float line=smoothstep(.035,.0,abs(d-(.32+.14*sin(TIME*.9+w.x*.25+1.2)+.10*a)))*step(.45,e+a*.4); foam=clamp(foam+line*.7,0.,1.); c=mix(c,mix(vec3(1.),vec3(.45,.72,1.),night),foam*.9);
	float vein=pow(1.-abs(n(w.xz*vec2(.55,.8)+a*1.3+TIME*.05)*2.-1.),9.)+.6*pow(1.-abs(n(w.xz*vec2(1.3,1.7)-TIME*.06)*2.-1.),12.); c+=(vein*.85+foam*.8+smoothstep(.62,.8,r)*.25)*vec3(.03,.85,.95)*max(smoothstep(.55,1.,night)*.55,midnight*1.3)*smoothstep(95.,18.,dist);
	if(shock>=0.){ float ss=abs(length(w.xz-vec2(131.,-2.))-shock); c+=vec3(.3,1.,1.2)*exp(-ss*.9)*.9*exp(-shock*.012); }
	vec3 lg=vec3(0.); for(int i=0;i<14;i++){ vec4 p=texelFetch(lamps,ivec2(i,0),0); vec4 k=texelFetch(lamps,ivec2(i,1),0); vec2 dd=vec2(w.x-p.x,(w.z-p.z)); float ref=exp(-dd.x*dd.x*2.4)*smoothstep(-13.,1.,dd.y)*step(dd.y,4.); lg+=k.rgb*k.a*ref*(.25+gl)*.55; } c+=lg*step(.05,d);
	ALBEDO=mix(c,hor*mix(1.,.8,night),smoothstep(120.,420.,dist)*.75);
}")
	sea.set_shader_parameter("bed", load(W + "seabed.png"))
	for q in [[Vector3(68, SEA, -24), Vector2(200, 72), Vector2i(130, 50)], [Vector3(68, SEA - 0.05, -280), Vector2(1200, 460), Vector2i(4, 4)]]:
		var m := MeshInstance3D.new()
		var p := PlaneMesh.new()
		p.size = q[1]
		p.subdivide_width = q[2].x
		p.subdivide_depth = q[2].y
		m.mesh = p
		m.material_override = sea
		m.position = q[0]
		add_child(m)

func leaf_shader(t2: Texture2D, front := false) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = shader("shader_type spatial;\nrender_mode specular_disabled, cull_disabled;\n" + COMMON + "
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable; uniform float px=0.; uniform float py=0.; uniform float push=0.; uniform float front=0.; uniform vec3 tone=vec3(1.); global uniform vec4 hero_g; uniform sampler2D nz : repeat_enable, filter_nearest; varying vec3 w; varying float sh;
void vertex(){ vec3 q=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; float k=COLOR.g; VERTEX.x+=(sin(TIME*1.5+q.x*.8+q.y)*.05+sin(TIME*3.1+q.x*2.3+q.z)*.02)*k; VERTEX.y+=sin(TIME*1.9+q.x*1.3)*.022*k; float d=length(vec2(q.x-px,q.y-py-.8)); VERTEX.x+=sign(q.x-px)*exp(-d*d*2.2)*push*.16*step(-1.7,q.z); w=q; sh=COLOR.r; }
void fragment(){ vec4 c=texture(tex,UV); if(c.a<.45) discard; " + Look.SEE + " if(front>.5){ float f=smoothstep(1.1,2.6,abs(w.x-px)); if(f<fract(52.98*fract(dot(floor(FRAGCOORD.xy),vec2(.0671,.00584))))) discard; }
	if(!FRONT_FACING) NORMAL=-NORMAL; vec3 a=c.rgb*mix(.42,1.15,sh)*mix(1.,.62,front)*tone; ALBEDO=a; ROUGHNESS=1.; EMISSION=a*lampglow(w,normalize(vec3(0.,.5,1.)))*.8+a*vec3(.02,.35,.42)*midnight*.6; }
void light(){ float nl=dot(NORMAL,LIGHT); DIFFUSE_LIGHT+=(max(nl,0.)*.75+.25*smoothstep(-.8,.6,nl))*mix(.18,1.,ATTENUATION)*LIGHT_COLOR*.3183; }")
	m.set_shader_parameter("tex", t2)
	m.set_shader_parameter("front", float(front))
	m.set_shader_parameter("nz", Look.noise())
	keep(m)
	tree_leaves.append(m)
	return m

func make_plants() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	var sets := {}
	for l in info.leaf:
		if not sets.has(l[4]):
			sets[l[4]] = []
		sets[l[4]].append(l)
	var fronts := []
	for q in [[21.4, 0.1, 4.7, 0.75], [27.2, 0.05, 4.9, 0.8], [44.6, 0.05, 4.8, 0.7], [59.5, 0.0, 4.9, 0.75], [71.4, 0.0, 4.9, 0.8], [124.2, -0.2, 5.6, 0.8]]:
		for i in 7:
			fronts.append([q[0] + rng.randf_range(-0.8, 0.8), q[1] + rng.randf_range(-0.5, 0.05), q[2] + rng.randf_range(-0.3, 0.2), q[3] * rng.randf_range(0.7, 1.05), "leaf_vine", 1])
	sets["front"] = fronts
	for k in sets:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for l in sets[k]:
			var c := Vector3(l[0], l[1], l[2])
			var r: float = l[3]
			for i in 8:
				var d := Vector3(rng.randfn(), rng.randfn() * 0.9 + 0.15, rng.randfn() + 0.5).normalized()
				var o := c + d * r * 0.42
				var u := Vector3(rng.randf_range(0.7, 1), rng.randf_range(-0.6, 0.6), rng.randf_range(-0.45, 0.45)).normalized()
				var v := d.cross(u).normalized() if absf(d.z) > 0.5 else Vector3(-u.y, u.x, 0.2).normalized()
				if v.y < 0:
					v = -v
				var s := r * rng.randf_range(0.62, 0.9)
				for j in [[-1, -1], [1, -1], [1, 1], [-1, -1], [1, 1], [-1, 1]]:
					var p: Vector3 = o + u * s * j[0] + v * s * j[1]
					var nn := ((p - c) / r + Vector3(0, 0.35, 0.35)).normalized()
					st.set_normal(nn)
					st.set_uv(Vector2(j[0] * 0.5 + 0.5, 0.5 - j[1] * 0.5))
					st.set_color(Color(clampf(0.42 + 0.55 * (p.y - c.y) / r + 0.25 * d.z, 0, 1), 1, 0))
					st.add_vertex(p)
		var m := MeshInstance3D.new()
		m.mesh = st.commit()
		m.material_override = leaf_shader(tex("leaf_vine" if k == "front" else k), k == "front")
		if k == "front":
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(m)
	# palms: bent trunks and drooping fronds
	var tr := SurfaceTool.new()
	tr.begin(Mesh.PRIMITIVE_TRIANGLES)
	var fr := SurfaceTool.new()
	fr.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p: Array in info.palm:
		var base := Vector3(p[0], p[2] - 0.4, p[1])
		var H: float = p[3]
		var at := func(u: float) -> Vector3: return base + Vector3(p[4] * 1.9 * u * u, H * u, 0.3 * sin(u * 2))
		for s in 22:
			var u0 := s / 22.0
			var u1 := (s + 1) / 22.0
			var a: Vector3 = at.call(u0)
			var b: Vector3 = at.call(u1)
			for i in 9:
				var c0 := Vector3(cos(i * TAU / 9), 0, sin(i * TAU / 9))
				var c1 := Vector3(cos((i + 1) * TAU / 9), 0, sin((i + 1) * TAU / 9))
				var r0 := lerpf(0.24, 0.12, u0) * 1.12
				var r1 := lerpf(0.24, 0.12, u1) * 0.94
				for q in [[a + c0 * r0, c0, i, 0], [b + c1 * r1, c1, i + 1, 1], [b + c0 * r1, c0, i, 1], [a + c0 * r0, c0, i, 0], [a + c1 * r0, c1, i + 1, 0], [b + c1 * r1, c1, i + 1, 1]]:
					tr.set_normal(q[1])
					tr.set_uv(Vector2(q[2] / 5.0, (s + q[3]) * 0.21))
					tr.set_uv2(Vector2.ZERO)
					tr.add_vertex(q[0])
		var top: Vector3 = at.call(1.0)
		for l in 17:
			var an: float = l * 2.4 + float(p[0])
			var d := Vector3(cos(an), 0, sin(an))
			var side := Vector3(-d.z, 0, d.x)
			var rise := 0.25 + 0.75 * (l % 3) / 2.0
			var L := rng.randf_range(2.3, 3.0)
			var prev := []
			for s in 9:
				var u := s / 8.0
				var c := top + d * L * u * (1 - 0.18 * u) + Vector3(0, rise * 1.5 * u - (1.3 + 0.9 * rise) * u * u * 1.15, 0)
				var wd := 0.46
				var droop := Vector3(0, -0.24, 0)
				var cur := [c - side * wd + droop, c, c + side * wd + droop]
				if s > 0:
					for e in 2:
						var quad := [[prev[e], (s - 1) / 8.0, e * 0.5], [cur[e], u, e * 0.5], [cur[e + 1], u, e * 0.5 + 0.5], [prev[e], (s - 1) / 8.0, e * 0.5], [cur[e + 1], u, e * 0.5 + 0.5], [prev[e + 1], (s - 1) / 8.0, e * 0.5 + 0.5]]
						for q in quad:
							fr.set_normal((Vector3(0, 1, 0.25) + side * (-0.7 if e == 0 else 0.7) + d * 0.3 * u).normalized())
							fr.set_uv(Vector2(q[1], q[2]))
							fr.set_color(Color(0.55 + 0.35 * rise, 0.4 + 2.2 * u, 0))
							fr.add_vertex(q[0])
				prev = cur
	var tm := MeshInstance3D.new()
	tm.mesh = tr.commit()
	var tmt := ShaderMaterial.new()
	tmt.shader = paint_shader
	tmt.set_shader_parameter("tex", tex("planks"))
	tmt.set_shader_parameter("tint", Color("a89078"))
	tm.material_override = keep(tmt)
	add_child(tm)
	var fm := MeshInstance3D.new()
	fm.mesh = fr.commit()
	fm.material_override = leaf_shader(tex("frond"))
	add_child(fm)
	var gs := SurfaceTool.new()
	gs.begin(Mesh.PRIMITIVE_TRIANGLES)
	for g in info.tuft:
		for k in 2:
			var a := rng.randf() * PI
			var u := Vector3(cos(a), 0, sin(a) * 0.6) * 0.3
			for q in [[-1, 0], [1, 0], [1, 1], [-1, 0], [1, 1], [-1, 1]]:
				gs.set_normal(Vector3(0, 0.8, 0.6))
				gs.set_uv(Vector2(q[0] * 0.5 + 0.5, 1.0 - q[1]))
				gs.set_color(Color(0.4 + 0.5 * q[1], q[1], 0))
				gs.add_vertex(Vector3(g[0], g[1] - 0.03, g[2]) + u * q[0] + Vector3(0, 0.46 * q[1], 0))
	var gm := MeshInstance3D.new()
	gm.mesh = gs.commit()
	gm.material_override = leaf_shader(tex("tuft"))
	add_child(gm)

func make_sky_things() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2
	for i in 11:
		var m := MeshInstance3D.new()
		var q := QuadMesh.new()
		var s := rng.randf_range(80, 150)
		q.size = Vector2(s * 1.25, s * 0.56)
		m.mesh = q
		var mt := ShaderMaterial.new()
		mt.shader = shader("shader_type spatial;\nrender_mode unshaded, shadows_disabled, depth_draw_never, fog_disabled;\nuniform sampler2D tex:source_color, repeat_disable; uniform vec3 hi:source_color; uniform vec3 lo:source_color; uniform float al=1.;\nvoid fragment(){ vec4 c=texture(tex,UV); float k=smoothstep(.45,1.,c.r); ALBEDO=mix(lo,hi,k); ALPHA=c.a*al; }")
		mt.set_shader_parameter("tex", tex("cloud%d" % (i % 3)))
		m.material_override = mt
		m.position = Vector3(-130 + i * 40 + rng.randf_range(-12, 12), s * 0.2 - 4 + rng.randf_range(-2, 7), -400 + i % 3 * 12)
		m.scale.x = -1 if i % 2 else 1
		mt.render_priority = -5
		add_child(m)
		clouds.append(m)
	for i in 9:
		var b := MeshInstance3D.new()
		b.mesh = ImmediateMesh.new()
		var bm := StandardMaterial3D.new()
		bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		bm.albedo_color = Color("fbfdff")
		bm.cull_mode = BaseMaterial3D.CULL_DISABLED
		b.material_override = bm
		b.position = Vector3(rng.randf_range(10, 130), rng.randf_range(6, 11), rng.randf_range(-34, -14))
		b.set_meta("s", rng.randf() * 9)
		add_child(b)
		birds.append(b)
	motes = CPUParticles3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.022
	sm.height = 0.044
	sm.radial_segments = 6
	sm.rings = 3
	motes.mesh = sm
	var mm := StandardMaterial3D.new()
	mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mm.albedo_color = Color(1.6, 1.4, 0.8)
	motes.material_override = mm
	motes.amount = 46
	motes.lifetime = 6
	motes.preprocess = 6
	motes.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	motes.emission_box_extents = Vector3(9, 2.2, 3.2)
	motes.gravity = Vector3(-0.05, 0.03, 0)
	motes.initial_velocity_min = 0.05
	motes.initial_velocity_max = 0.25
	motes.spread = 180
	motes.scale_amount_curve = curve([[0, 0], [0.5, 1], [1, 0]])
	add_child(motes)

func curve(p: Array) -> Curve:
	var c := Curve.new()
	for q in p:
		c.add_point(Vector2(q[0], q[1]))
	return c

func person_mat() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = people_shader
	if not Hero3.line_mat:
		Hero3.line_mat = ShaderMaterial.new(); Hero3.line_mat.shader = Hero3.code(Hero3.LINE)
	m.next_pass = Hero3.line_mat
	return keep(m)

func make_people() -> void:
	hero = Hero3.new()
	add_child(hero)
	hero.setup("hero", person_mat(), true)
	for n in info.npc:
		var p: Node3D = Hero3.new()
		add_child(p)
		p.setup(n[0], person_mat())
		p.position = Vector3(n[1], ground(n[1]), n[2])
		p.face = -1
		p.turn = 0.9
		npcs[n[0]] = p
	for q in QUESTS:
		items[q] = []
		for i in 3:
			var sx: float = QUESTS[q].spots[i]
			var z := 0.35 if q != "shop" else -0.9
			var b := bulb(Vector3(sx, ground(sx) + (0.32 if q != "shop" else 1.25), z), {"cook": 0.12, "shop": 0.2, "fish": 0.15}[q], {"cook": Color("ffe23f"), "shop": Color("ff8f6b"), "fish": Color("ff5a3d")}[q], 9.0, 1.0)
			b.scale.y = {"cook": 0.82, "shop": 1.25, "fish": 1.0}[q]
			b.hide()
			items[q].append(b)

func make_sound() -> void:
	for n in ["amb_sea", "amb_birds", "amb_night", "amb_town"]:
		var p := AudioStreamPlayer.new()
		var s: AudioStreamOggVorbis = load("res://assets/%s.ogg" % n)
		s.loop = true
		p.stream = s
		p.volume_db = -60
		add_child(p)
		p.play()
		amb[n] = p
	for s in ["stone", "wood", "sand"]:
		steps[s] = []
		for i in 3:
			var p := AudioStreamPlayer.new()
			p.stream = load("res://assets/step_%s%d.wav" % [s, i])
			add_child(p)
			steps[s].append(p)
	Game.play_music("day")
	music2 = AudioStreamPlayer.new()
	music2.bus = "Music"
	var ns: AudioStreamOggVorbis = load("res://assets/night.ogg")
	ns.loop = true
	music2.stream = ns
	music2.volume_db = -60
	add_child(music2)
	music2.play()

# ------------------------------------------------------------ ground, light, camera

func ground(p: float) -> float:
	var k := [[-6, 1.6], [15.2, 1.6], [18.2, 0], [72, 0], [74.4, -1.0], [90, -1.15], [92.4, -0.35]]
	for i in k.size() - 1:
		if p <= k[i + 1][0]:
			var v := lerpf(k[i][1], k[i + 1][1], clampf((p - k[i][0]) / (k[i + 1][0] - k[i][0]), 0, 1))
			return v
	if p < 120:
		return -0.35 + 0.75 * sin(PI * (p - 92.4) / 27.6)
	return -0.35 + 0.95 * clampf((p - 120) / 3, 0, 1) + (0.06 if p > 123 else 0.0)

func paint_time() -> void:
	var i := 0
	while i < DAY.size() - 2 and tod > DAY[i + 1][0]:
		i += 1
	var a: Array = DAY[i]
	var b: Array = DAY[i + 1]
	var k := clampf((tod - a[0]) / (b[0] - a[0]), 0, 1)
	var c := func(j: int) -> Color: return Color(a[j]).lerp(Color(b[j]), k)
	var night := smoothstep(0.62, 0.92, tod)
	var dusk := smoothstep(0.2, 0.5, tod) * (1 - smoothstep(0.62, 0.78, tod))
	sky.set_shader_parameter("top", c.call(1))
	sky.set_shader_parameter("hor", c.call(2))
	sky.set_shader_parameter("glowc", c.call(3))
	sky.set_shader_parameter("night", night)
	sky.set_shader_parameter("dusk", dusk)
	sky.set_shader_parameter("suny", lerpf(0.34, -0.06, smoothstep(0.2, 0.66, tod)))
	sky.set_shader_parameter("moony", lerpf(-0.14, 0.235, smoothstep(0.64, 0.98, tod)))
	sun.light_color = c.call(3)
	RenderingServer.global_shader_parameter_set("night_g", night)
	sun.light_energy = 1.5 * lerpf(a[4], b[4], k) * lerpf(0.66, 1.0, smoothstep(0.55, 0.75, tod))
	sun.rotation_degrees = Vector3(lerpf(-46, -19, smoothstep(0.05, 0.6, tod)) if tod < 0.68 else lerpf(-19, -44, smoothstep(0.68, 0.95, tod)), lerpf(38, 52, smoothstep(0, 0.6, tod)) if tod < 0.68 else lerpf(52, -30, smoothstep(0.68, 0.9, tod)), 0)
	env.ambient_light_color = c.call(5)
	env.ambient_light_energy = lerpf(a[6], b[6], k)
	env.fog_light_color = c.call(7)
	for q in clouds:
		q.material_override.set_shader_parameter("hi", c.call(8))
		q.material_override.set_shader_parameter("lo", c.call(9))
		q.material_override.set_shader_parameter("al", lerpf(1.0, 0.62, night))
	if night != was_night or ending != was_end:
		was_night = night
		was_end = ending
		for m in mats:
			m.set_shader_parameter("night", night)
			m.set_shader_parameter("midnight", ending)
	sea.set_shader_parameter("hor", c.call(2))
	sea.set_shader_parameter("top", c.call(1))
	sea.set_shader_parameter("dusk", smoothstep(0.25, 0.55, tod))
	for w in windows:
		w.set_shader_parameter("a", c.call(1))
		w.set_shader_parameter("b", c.call(2))
	# every lamp wakes up on its own, a little after the last one
	for g in glows:
		var v: float = g[2] * smoothstep(g[1], g[1] + 0.012, tod)
		if g.size() < 4:
			g.append(-1.0)
		if absf(g[3] - v) > 0.001:
			g[3] = v
			g[0].set_shader_parameter("on", v)
	hero.night = night
	var em: StandardMaterial3D = hero.get_meta("eye")
	em.albedo_color = Color.WHITE.lerp(Color(0.72, 0.8, 1.0), night)
	for n in npcs:
		npcs[n].get_meta("eye").albedo_color = em.albedo_color

func feed_lamps() -> void:
	var c := cam.position.x
	var best := []
	for l in lamps:
		var on := smoothstep(l.on, l.on + 0.012, tod)
		if on > 0.01:
			best.append([absf(l.p.x - c) + absf(l.p.z) * 0.2, l, on])
	best.sort_custom(func(a, b): return a[0] < b[0])
	for i in 14:
		if i < best.size() and best[i][0] < 17:
			var l: Dictionary = best[i][1]
			var f: float = best[i][2] * l.k * (0.93 + 0.07 * sin(t * 7 + l.s) * sin(t * 11.3 + l.s)) * smoothstep(17.0, 13.0, best[i][0])
			lamp_img.set_pixel(i, 0, Color(l.p.x, l.p.y, l.p.z, l.r))
			lamp_img.set_pixel(i, 1, Color(l.c.r, l.c.g, l.c.b, f))
		else:
			lamp_img.set_pixel(i, 1, Color(0, 0, 0, 0))
	lamp_tex.update(lamp_img)

func shot(p: float) -> Array:
	for i in SHOTS.size() - 1:
		if p <= SHOTS[i + 1][0]:
			var k := smoothstep(0, 1, clampf((p - SHOTS[i][0]) / float(SHOTS[i + 1][0] - SHOTS[i][0]), 0, 1))
			return [lerpf(SHOTS[i][1], SHOTS[i + 1][1], k), lerpf(SHOTS[i][2], SHOTS[i + 1][2], k), lerpf(SHOTS[i][3], SHOTS[i + 1][3], k)]
	return SHOTS[-1].slice(1)

func camera(dt: float, snap := false) -> void:
	var s := shot(x)
	var gy := lerpf(ground(x), y, 0.35)
	var ahead := clampf(vx * 0.42, -1.7, 1.7)
	var want := Vector3(clampf(x + ahead, -1.2, 139), gy + s[1], s[0]) + extra_cam
	var aim := Vector3(want.x - extra_cam.x * 0.2, gy + s[2] + extra_cam.y * 0.9, 0)
	var k := 1.0 if snap else 1 - exp(-2.6 * dt)
	cam_at = cam_at.lerp(want, k)
	look_at_ = look_at_.lerp(aim, k)
	cam.position = cam_at + Vector3(0, sin(t * 0.7) * 0.012, 0)
	cam.look_at(Vector3(cam_at.x, look_at_.y, 0))
	if shake > 0:
		shake -= dt
		cam.h_offset = sin(t * 61) * shake * 0.05
		cam.v_offset = cos(t * 73) * shake * 0.05

var shake := 0.0

# ------------------------------------------------------------ playing

func down(k: Key, n: String) -> bool:
	return bool(Input.is_physical_key_pressed(k) or auto.get(n, false) or n in hud.held.values() or (n == "sprint" and hud.sprinting()))

func tap(k: Key, n: String) -> bool:
	var now := Input.is_physical_key_pressed(k)
	var was: bool = keys.get(n, false)
	keys[n] = now
	return (now and not was) or hud.take(n)

func _process(dt: float) -> void:
	dt = minf(dt, 0.05)
	t += dt
	if tap(KEY_ESCAPE, "esc") and not leaving:
		leaving = true
		Game.save_game()
		Game.go("menu")
		return
	var use := tap(KEY_E, "use")
	var jump := tap(KEY_SPACE, "jump") or tap(KEY_W, "jump2")
	var mx := 0.0
	if not busy:
		mx = clampf(hud.stick.x + float(down(KEY_D, "right") or down(KEY_RIGHT, "right")) - float(down(KEY_A, "left") or down(KEY_LEFT, "left")), -1, 1)
	var run := not Input.is_physical_key_pressed(KEY_SHIFT)
	vx = move_toward(vx, mx * (4.3 if run else 1.9), dt * 15)
	x = clampf(x + vx * dt, -4.6, 138.5)
	var g := ground(x)
	var on := y <= g + 0.02
	if jump and on and not busy:
		vy = 5.6
		on = false
		Game.play("jump")
	vy -= 14.5 * dt
	y += vy * dt
	if y <= g or (on and vy <= 0 and y - g < 0.14):
		y = lerpf(y, g, minf(1, dt * 22)) if absf(y - g) < 0.2 and y < g else g
		if vy < -4:
			foot_sound(1.0)
		vy = 0
		on = true
	hero.position = Vector3(x, y, 0)
	hero.speed = absf(vx)
	hero.vy = vy
	hero.grounded = on
	if absf(mx) > 0.1:
		hero.face = signf(mx)
	if not posing:
		if not on:
			hero.pose("up" if vy > 0 else "fall")
		elif absf(vx) > 0.35:
			var amp := clampf((absf(vx) - 1.3) / 2.6, 0, 1)
			hero.phase += dt * absf(vx) / lerpf(0.185, 0.31, amp)
			hero.stride(amp)
			var f := int(floor((hero.phase + 0.6) / PI))
			if f != foot:
				foot = f
				foot_sound(lerpf(0.5, 1.0, amp))
		else:
			hero.pose("idle")
	hero.mat.set_shader_parameter("aura", hero.power)
	hero.apply(dt)
	# time only moves forward, and only while you explore
	far = maxf(far, x)
	if not finishing:
		tod_goal = lerpf(0.0, 0.9, clampf((far - 14) / 112.0, 0, 1))
	tod = move_toward(tod, tod_goal, dt * 0.05)
	paint_time()
	feed_lamps()
	camera(dt)
	animate_world(dt)
	sounds(dt)
	people(use, dt)
	for n in NAMES:
		if x >= n[0] and n[0] <= x:
			var last_name: String = n[1]
			set_meta("n", last_name)
	if get_meta("n", "") != place:
		var first := place == ""
		place = get_meta("n")
		if not first and not busy:
			hud.say(place, 2.6)

var leaving := false
var posing := false
var finishing := false

func foot_sound(v: float) -> void:
	var s := "wood" if x < 15.2 or (x > 91 and x < 122) else ("sand" if x > 74 and x < 91 else "stone")
	var p: AudioStreamPlayer = steps[s].pick_random()
	p.volume_db = linear_to_db(v) - 5
	p.pitch_scale = randf_range(0.92, 1.1)
	p.play()
	if s == "sand":
		print_foot()

func print_foot() -> void:
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(0.26, 0.11)
	q.orientation = PlaneMesh.FACE_Y
	m.mesh = q
	var mt := StandardMaterial3D.new()
	mt.albedo_texture = load("res://art2d/soft.png")
	mt.albedo_color = Color(0.36, 0.24, 0.14, 0.85)
	mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.material_override = mt
	m.position = Vector3(x, ground(x) + 0.03, 0.09 if foot % 2 else -0.09)
	add_child(m)
	prints.append(m)
	if prints.size() > 40:
		prints.pop_front().queue_free()

func animate_world(dt: float) -> void:
	for m in tree_leaves:
		m.set_shader_parameter("px", x)
		m.set_shader_parameter("py", y)
		m.set_shader_parameter("push", clampf(absf(vx) * 0.5, 0.25, 1.4))
	for i in clouds.size():
		clouds[i].position.x += dt * 0.5
		if clouds[i].position.x > 330:
			clouds[i].position.x -= 440
	for i in boats.size():
		var b: Node3D = boats[i]
		b.position.x += dt * (0.35 + 0.1 * i)
		if b.position.x > 190:
			b.position.x = -50
		b.position.y = SEA + 0.12 * sin(t * 0.9 + i)
		b.rotation.z = 0.05 * sin(t * 0.8 + i * 2)
	var bird_on := tod < 0.74
	for b in birds:
		b.visible = bird_on
		var s: float = b.get_meta("s")
		b.position.x += dt * (1.6 + 0.3 * sin(s)) * (1 if tod < 0.55 else 2.2)
		b.position.y += sin(t * 0.6 + s) * dt * 0.3
		if b.position.x > cam.position.x + 40:
			b.position.x -= 80
		var f := sin(t * 5.5 + s) * (0.5 + 0.5 * sin(t * 0.5 + s))
		var im: ImmediateMesh = b.mesh
		im.clear_surfaces()
		im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		for sd in [-1, 1]:
			for v in [Vector3(0.18, 0, 0), Vector3(-0.12, 0, 0), Vector3(-0.04, 0.24 * f + 0.1, 0.42 * sd), Vector3(0.1, 0.22 * f + 0.1, 0.40 * sd), Vector3(0.18, 0, 0), Vector3(-0.04, 0.24 * f + 0.1, 0.42 * sd), Vector3(-0.02, 0.24 * f + 0.1, 0.4 * sd), Vector3(0.08, 0.22 * f + 0.1, 0.4 * sd), Vector3(-0.16, 0.14 * f + 0.02, 0.82 * sd)]:
				im.surface_add_vertex(v)
		for v in [Vector3(0.3, 0.02, 0), Vector3(-0.28, 0.03, 0.05), Vector3(-0.28, 0.03, -0.05), Vector3(0.3, 0.02, 0), Vector3(-0.2, -0.05, 0), Vector3(-0.28, 0.05, 0)]:
			im.surface_add_vertex(v)
		im.surface_end()
	motes.position = Vector3(cam.position.x, ground(x) + 1.8, -0.2)
	motes.material_override.albedo_color = Color(1, 0.97, 0.85, 1).lerp(Color(1.8, 1.7, 0.7), smoothstep(0.6, 0.8, tod)).lerp(Color(0.5, 1.9, 2.1), ending)
	var beacon := smoothstep(0.7, 0.78, tod)
	beam.material_override.set_shader_parameter("on", beacon)
	var ang := t * 0.45
	var dir := Vector3(cos(ang), -0.03, sin(ang))
	beam.position = Vector3(134, 13.2, -5.2) + dir * 45
	beam.basis = Basis(Quaternion(Vector3.UP, -dir))
	if finishing:
		ruins.position.y = lerpf(-17, -0.6, smoothstep(0.1, 1.0, ending))
		for r in ruin_mat:
			r[0].set_shader_parameter("on", r[1] * ending * (0.8 + 0.2 * sin(t * 2)))

func sounds(dt: float) -> void:
	var near := func(a: float, b: float, f: float) -> float: return smoothstep(a - f, a, x) * (1 - smoothstep(b, b + f, x))
	var indoors := 1 - smoothstep(9.0, 12.5, x)
	var night := smoothstep(0.62, 0.85, tod)
	var want := {"amb_sea": lerpf(0.16, 1.0, near.call(73, 140, 14)) * (1 - 0.6 * indoors) + 0.18 * near.call(34, 46, 6), "amb_birds": 0.95 * (1 - night) * (1 - 0.7 * indoors) * (1 - 0.6 * near.call(94, 140, 8)), "amb_night": night * 0.9, "amb_town": near.call(36, 69, 9) * (1 - 0.8 * night)}
	for n in amb:
		var v: float = db_to_linear(amb[n].volume_db)
		amb[n].volume_db = linear_to_db(maxf(0.001, lerpf(v, want[n] * 1.15, minf(1, dt * 1.6))))
	var k := smoothstep(0.6, 0.78, tod)
	if not leaving:
		Game.music.volume_db = linear_to_db(maxf(0.001, cos(k * PI / 2) * 0.62))
		music2.volume_db = linear_to_db(maxf(0.001, sin(k * PI / 2) * 0.66 * (1 - ending * 0.7)))

func people(use: bool, dt: float) -> void:
	var tip := ""
	var key := "Tap Use" if hud.touch else "Press E"
	for q in QUESTS:
		var Q: Dictionary = QUESTS[q]
		var p: Node3D = npcs[Q.npc]
		var d := x - p.position.x
		p.pose("idle")
		if absf(d) < 5:
			p.face = signf(d) if absf(d) > 0.3 else p.face
		if absf(d) < 1.7 and not busy:
			tip = "%s to talk to %s" % [key, Q.who]
			if use:
				use = false
				talk(q)
		if state[q] == 1:
			for i in 3:
				var b: MeshInstance3D = items[q][i]
				if b.has_meta("got"):
					continue
				b.show()
				b.rotation.y += dt * 2
				b.material_override.set_shader_parameter("on", 0.45 + 0.25 * sin(t * 4 + i))
				if q != "shop" and absf(b.position.x - x) < 0.6 and y < ground(x) + 1.2:
					grab(q, b)
				elif q == "shop" and absf(b.position.x - x) < 1.0 and not busy:
					tip = "%s to light the lantern" % key
					if use:
						use = false
						grab(q, b)
		for b in items[q]:
			if b.has_meta("got") and q == "shop":
				b.material_override.set_shader_parameter("on", 2.6)
	var w: Node3D = npcs["npc_walk"]
	var ph := fmod(t * 0.9, 26.0)
	var wx := 57.0 + (ph if ph < 13 else 26 - ph)
	w.face = 1.0 if ph < 13 else -1.0
	w.speed = 0.9
	w.turn = 0.35
	w.position = Vector3(wx, 0, 1.25)
	w.phase += dt * 0.9 / 0.185
	w.stride(0.0)
	for n in npcs:
		npcs[n].visible = absf(npcs[n].position.x - cam.position.x) < 14 and not (n == "npc_walk" and tod > 0.72)
		if npcs[n].visible:
			npcs[n].apply(dt)
	if x > 129.6 and x < 132.8 and not busy:
		var n2 := 0
		for q in state:
			n2 += int(state[q] == 2)
		tip = "%s to wait for midnight" % key if n2 == 3 else "Something is missing. You need all 3 souvenirs."
		if use and n2 == 3:
			midnight()
	hud.hint = tip if not busy else ""

func grab(q: String, b: MeshInstance3D) -> void:
	b.set_meta("got", true)
	if q != "shop":
		b.hide()
	else:
		lamps.append({"p": b.position + Vector3(0, 0, 0.3), "c": Color(1, 0.55, 0.35), "r": 4.2, "k": 1.6, "on": -1.0, "s": 1.0})
	found[q] += 1
	Game.play("pickup", 1 + found[q] * 0.06)
	set_goal()
	if found[q] == 3:
		hud.say("That's all three! Go back to %s." % QUESTS[q].who, 3.0)

func talk(q: String) -> void:
	var Q: Dictionary = QUESTS[q]
	busy = true
	hud.hint = ""
	hero.face = signf(npcs[Q.npc].position.x - x + 0.01)
	npcs[Q.npc].pose("reach")
	var s := ""
	if state[q] == 0:
		s = Q.ask
		state[q] = 1
	elif state[q] == 1:
		s = Q.wait if found[q] < 3 else Q.done
	else:
		s = Q.after
	await speak(Q.who, s)
	if state[q] == 1 and found[q] >= 3:
		state[q] = 2
		if not Game.data["w_" + Q.gift]:
			Game.data["w_" + Q.gift] = true
			Game.data.coins += Game.DAY_COINS
		Game.save_game()
		Game.play("win")
		posing = true
		hero.pose("win")
		hud.title({"shell": "MAGICAL SEASHELL", "coral": "GLOWING CORAL", "net": "FISHERMAN'S NET"}[Q.gift], "Souvenir found     +%d coins" % Game.DAY_COINS, 2.8)
		await get_tree().create_timer(2.2).timeout
		posing = false
	set_goal()
	busy = false

func speak(who: String, s: String) -> void:
	hud.say(s, 60.0, who)
	await get_tree().create_timer(0.35).timeout
	var a := t
	while t - a < 1.8 + s.length() * 0.065:
		if not hud.asking and (tap(KEY_E, "use") or tap(KEY_SPACE, "jump")):
			break
		await get_tree().process_frame
	hud.line.life = hud.line.t + 0.35

func midnight() -> void:
	busy = true
	finishing = true
	hud.goal = ""
	hud.hint = ""
	hud.bars_goal = 1
	hero.face = -1
	tod_goal = 1.0
	hud.say("You sit by the light and wait as the stars come out.", 3.4)
	var a := t
	while t - a < 3.6:
		await get_tree().process_frame
	Game.play("chime")
	hud.title("MIDNIGHT", "The souvenirs awaken", 2.6)
	posing = true
	a = t
	Game.play("magic")
	while t - a < 3.0:
		hero.pose("float")
		hero.power = sin(PI * clampf((t - a) / 3.0, 0, 1)) * 1.2 + 0.15
		sea.set_shader_parameter("shock", (t - a) * 26)
		await get_tree().process_frame
	Game.play("rumble")
	hud.say("Beneath the glowing water, old stones begin to move.", 4.6)
	hero.pose("guard")
	a = t
	while t - a < 6.0:
		var k := (t - a) / 6.0
		ending = smoothstep(0, 1, k)
		extra_cam = Vector3(-13 * smoothstep(0, 0.8, k), 2.6 * smoothstep(0, 1, k), 5.5 * smoothstep(0, 1, k))
		shake = 0.8 * (1 - k)
		sea.set_shader_parameter("shock", 78 + (t - a) * 26)
		await get_tree().process_frame
	Game.play("roar")
	shake = 1.6
	hud.flash = 0.8
	Game.play("thunder")
	await get_tree().create_timer(1.5).timeout
	leaving = true
	Game.arrive_at_night = true
	Game.go("kraken")
