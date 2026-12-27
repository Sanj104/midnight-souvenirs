extends "res://scripts/walk.gd"
## Every holiday place runs on this script; what it contains comes from world/<place>/place.json.
## Day: follow clues to souvenirs and weapons. Night: three trials. Then the boss.
const LAND := 0.0
const HERO_SPEED := 6.4
const SPRINT := 10.4
var W0: Dictionary
var kit: Dictionary
var hmap: PackedFloat32Array
var n := 0
var step := 1.5
var half := 450.0
var splat: Image
var pos := Vector3(60, 5, 118)
var vel := Vector3.ZERO
var cam_yaw := PI
var cam_pitch := 0.24
var cam_dist := 4.3
var on_ground := true
var swim := false
var stamina := 100.0
var winded := false             # out of breath: no running or gliding until the bar has filled up again
var hp := 100.0
var energy := 100.0
var cools := [0.0, 0.0, 0.0]
var act := ""
var act_t := 0.0
var struck := false
var queued := false
var safe := 0.0
var guard_t := 9.0
var shield := 0.0
var boxes := {}               # solids sorted into 12 m squares
var decks := []
var foes := []
var checkpoint := Vector3(60, 5, 118)
var is_night := false
var day_clock := 0.0
var overlay: Control
var map_tex: Texture2D
var grass: MultiMeshInstance3D
var grass_at := Vector3.INF
var zoom_to := 4.3
var air_jumps := 0
var air_t := 0.0
var jump_t := 0.0
var gliding := false
var canopy: MeshInstance3D
var bursts := []
var folk := []
var hitlist := []
var freeze_t := 0.0
var swing: MeshInstance3D
var trail_pts := []
var dome: MeshInstance3D
var wave: MeshInstance3D
var danger := 0.0
var fallen := 0

var kit_mesh := {}
var leaf_mats := {}
var decks_round := []
var wave_t := 9.0
var shock_at := []
var war: AudioStreamPlayer

func hgt(x: float, z: float) -> float:
	var u := clampf((x + half) / step, 0, n - 1.001)
	var v := clampf((z + half) / step, 0, n - 1.001)
	var i := int(u)
	var j := int(v)
	var a := u - i
	var b := v - j
	var k := j * n + i
	return lerpf(lerpf(hmap[k], hmap[k + 1], a), lerpf(hmap[k + n], hmap[k + n + 1], a), b)

func slope(x: float, z: float) -> Vector3:
	return Vector3(hgt(x - 0.7, z) - hgt(x + 0.7, z), 1.4, hgt(x, z - 0.7) - hgt(x, z + 0.7)).normalized()

## Highest thing to stand on at a point: land, bridges, piers, seal platforms.
func big_sky() -> void:
	sky.shader = shader("
shader_type sky;
uniform vec3 top : source_color; uniform vec3 hor : source_color; uniform vec3 glowc : source_color; uniform float night=0.; uniform float dusk=0.; uniform vec3 sund=vec3(0.,1.,0.); uniform vec3 moond=vec3(0.,-1.,0.); uniform vec3 hi:source_color; uniform vec3 lo:source_color; uniform float suny=0.; uniform float moony=0.; uniform float storm=0.; uniform float aurora=0.; uniform float moonk=0.; uniform float milky=0.; uniform float puffs=1.; uniform sampler2D ridge : filter_linear, repeat_enable; uniform float ridgeh=.17; uniform vec3 far0:source_color=vec3(.4,.6,.8);
uniform sampler2D clouds : filter_linear, repeat_enable; uniform sampler2D moon : source_color, filter_linear, repeat_disable; uniform sampler2D waves : filter_linear, repeat_enable;
float h(vec2 p){ p=fract(p*vec2(123.34,456.21)); p+=dot(p,p+45.32); return fract(p.x*p.y); }
void sky(){
	vec3 d=EYEDIR; float y=max(d.y,0.); vec3 c=mix(hor,top,1.-exp(-y*3.4)); float sd=max(dot(d,sund),0.); float az=atan(d.x,d.z)/6.28318;
	if(night<.99){ c+=glowc*(pow(sd,8.)*.22*(.4+dusk)+pow(sd,90.)*.45)*(1.-night); vec3 sx=normalize(cross(sund,vec3(0.,1.,0.))); vec3 sy=cross(sx,sund); float ra=atan(dot(d,sy),dot(d,sx)); c+=glowc*.055*(1.-night)*pow(sd,3.)*smoothstep(.45,.8,textureLod(waves,vec2(ra*.32,.3+TIME*.003),0.).r); c=mix(c,vec3(1.35,1.25,1.05),smoothstep(.9988,.9992,sd)*(1.-night)); }
	if(night>.01){ vec3 q=d*110.; vec3 g=floor(q); float r=h(g.xy+g.z*7.3); float st=step(.985,r)*smoothstep(.42,.06,length(fract(q)-.5)); float big=step(.9985,r); c+=st*night*(.35+.65*h(g.yz)+big*1.6)*(.7+.3*sin(TIME*2.+h(g.xz)*60.))*smoothstep(.0,.12,d.y)*vec3(.88,.94,1.);
		float mw=exp(-pow((d.y-.55-.45*sin(az*6.28+1.2))*3.4,2.))*textureLod(waves,vec2(az*1.,d.y*.12),0.).r; mw=smoothstep(.15,.85,mw); c+=mw*night*mix(vec3(.04,.06,.14),vec3(.15,.05,.27),milky);
		vec3 mx=normalize(cross(moond,vec3(0.,1.,0.))); vec3 my=cross(mx,moond); float md=dot(d,moond); vec2 mu=vec2(dot(d,mx),dot(d,my))/.088; float ml=length(mu); 
		if(moonk>1.5){ c+=vec3(1.,.16,.06)*night*step(0.,md)*(exp(-max(ml-1.,0.)*2.1)*.75+exp(-max(ml-1.,0.)*11.)*1.3*(.7+.5*textureLod(waves,vec2(atan(mu.y,mu.x)*.6,TIME*.01),0.).r)); c=mix(c,vec3(.035,.008,.016),smoothstep(1.02,.99,ml)*step(0.,md)*night); }
		else { c+=vec3(.40,.60,1.)*night*step(0.,md)*mix(1.,smoothstep(.94,1.02,ml),step(.5,moonk))*(exp(-max(ml-1.,0.)*1.15)*.34+exp(-max(ml-1.,0.)*7.)*.22); if(ml<1.02 && md>0.){ vec4 mc=texture(moon,vec2(mu.x,-mu.y)*.5+.5); float cr=moonk>.5?smoothstep(.96,1.02,length(mu-vec2(.42,.16))):1.; c=mix(c,pow(mc.rgb,vec3(.85))*1.22,mc.a*night*cr); } } }
	float el=asin(clamp(d.y,0.,1.))/1.05; if(el<1.){ vec3 k=texture(clouds,vec2(az+TIME*.00022,1.-el)).rgb; float a=k.r*mix(puffs,1.,storm*.4)*smoothstep(1.,.80,el); float l=clamp(k.g*mix(1.,.55,storm),0.,1.); vec3 cc=mix(lo,hi,smoothstep(.25,.95,l)); cc+=glowc*pow(sd,6.)*.22*(1.-night)*l; if(night>.01){ float md2=max(dot(d,moond),0.); cc+=mix(vec3(.25,.36,.60),vec3(.75,.10,.06),step(1.5,moonk))*pow(md2,5.)*night*l*.7; } c=mix(c,cc,a*mix(1.,.80,night)); }
	if(storm>0.) c=mix(c,c*vec3(.62,.66,.74),storm*.6);
	if(aurora>0. && d.y>.02){ vec2 u=d.xz/(d.y+.25); float a=0.; for(int i=0;i<3;i++){ float k=float(i); float x=textureLod(waves,vec2(u.x*.12+k*.31,TIME*.006+k*.2),0.).r*2.6-1.2+k*.75; a+=exp(-abs(u.y-x)*4.)*(.45+.75*textureLod(waves,vec2(u.x*.9+TIME*.03,k*.3),0.).r); } c+=mix(vec3(.15,1.,.55),vec3(.55,.3,1.),smoothstep(.15,.75,d.y))*a*.62*aurora*night*smoothstep(.02,.2,d.y); }
	if(d.y<ridgeh){ vec3 q=texture(ridge,vec2(az,clamp(1.-asin(max(d.y,0.))/ridgeh,.004,.996))).rgb; vec3 rc=mix(mix(far0,hor,.22),mix(hi,hor,.25),smoothstep(.25,1.,q.r)); rc=mix(rc,mix(top,hor,.35)*mix(.75,1.5,q.r),night*.80); rc=mix(rc,hor,smoothstep(.055,.0,d.y)*.55); rc+=vec3(1.,.68,.30)*q.b*night*1.1; c=mix(c,rc,q.g*step(0.,d.y+.001)); }
	COLOR=c;
}")
	sky.set_shader_parameter("clouds", tex("clouds"))
	sky.set_shader_parameter("moon", tex("moon"))
	sky.set_shader_parameter("waves", tex("waves"))
	sky.set_shader_parameter("moonk", float(look.get("moon", 0.0)))
	sky.set_shader_parameter("milky", float(look.get("milky", 0.0)))
	sky.set_shader_parameter("ridge", tex("ridge_" + id))
	sky.set_shader_parameter("far0", Color({"norway": "5c86b8", "brazil": "3f8f74", "egypt": "d0a878", "baghdad": "b8967c", "florence": "7f9f7a", "mexico": "4c9076", "japan": "5c84b0", "london": "8296ac", "home": "6aa27c"}.get(id, "5f9fc0")))

func add_solid(kind: String, x: float, z: float, a: float, b: float, yaw: float, y0: float, y1: float) -> void:
	var s := [kind, Vector2(x, z), a, b, yaw, y0, y1]
	var r := maxf(a, b) * 1.45 + 1.0 if kind == "box" else a + 1.0
	for i in range(int(floor((x - r) / 12)), int(floor((x + r) / 12)) + 1):
		for j in range(int(floor((z - r) / 12)), int(floor((z + r) / 12)) + 1):
			var k := Vector2i(i, j)
			if not boxes.has(k):
				boxes[k] = []
			boxes[k].append(s)

func push(p: Vector3, rad: float) -> Vector3:
	for s in boxes.get(Vector2i(int(floor(p.x / 12)), int(floor(p.z / 12))), []):
		if s.size() > 7 or p.y > s[6] or p.y < s[5] - 2.0:
			continue
		var d := Vector2(p.x, p.z) - (s[1] as Vector2)
		if s[0] == "cyl":
			var r: float = s[2] + rad
			if d.length_squared() < r * r and d.length_squared() > 0.0001:
				d = d.normalized() * r
				p.x = s[1].x + d.x
				p.z = s[1].y + d.y
		else:
			var l := d.rotated(s[4])
			var ax: float = s[2] + rad - absf(l.x)
			var az: float = s[3] + rad - absf(l.y)
			if ax > 0 and az > 0:
				if ax < az:
					l.x += ax * (1.0 if l.x >= 0 else -1.0)
				else:
					l.y += az * (1.0 if l.y >= 0 else -1.0)
				d = l.rotated(-s[4])
				p.x = s[1].x + d.x
				p.z = s[1].y + d.y
	if p.x > 3500 and p.x < 4600 and delve and delve.built:
		p = delve.keep_out(p, rad)
	return p

func leaf_mesh(list: Array, rng: RandomNumberGenerator, cards := 7) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for l in list:
		var c := Vector3(l[0], l[1], l[2])
		var r: float = l[3]
		for i in cards:
			var d := Vector3(rng.randfn(), rng.randfn() * 0.9 + 0.25, rng.randfn()).normalized()
			var o := c + d * r * 0.42
			var u := d.cross(Vector3(rng.randfn(), rng.randfn() + 1.2, rng.randfn())).normalized()
			var v := d.cross(u).normalized()
			if v.y < 0:
				v = -v
			var s := r * rng.randf_range(0.68, 0.95)
			for j in [[-1, -1], [1, -1], [1, 1], [-1, -1], [1, 1], [-1, 1]]:
				var p: Vector3 = o + u * s * j[0] + v * s * j[1]
				st.set_normal(((p - c) / r + Vector3(0, 0.4, 0)).normalized())
				st.set_uv(Vector2(j[0] * 0.5 + 0.5, 0.5 - j[1] * 0.5))
				st.set_color(Color(clampf(0.45 + 0.5 * (p.y - c.y) / r, 0, 1), 1, 0))
				st.add_vertex(p)
	return st.commit()

func many(mesh: Mesh, xs: Array, mat: Material = null, reach := 0.0, shadow := true) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xs.size()
	for i in xs.size():
		mm.set_instance_transform(i, xs[i])
	var m := MultiMeshInstance3D.new()
	m.multimesh = mm
	if mat:
		m.material_override = mat
	if reach > 0:
		m.visibility_range_end = reach
	if not shadow:
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	return m

func leafy(k: String) -> ShaderMaterial:
	if not leaf_mats.has(k):
		leaf_mats[k] = leaf_shader(tex(k))
		leaf_mats[k].set_shader_parameter("tone", Vector3(0.90, 0.78, 0.74) if k != "frond" else Vector3(0.84, 0.76, 0.72))
		leaf_mats[k].set_shader_parameter("push", 0.0)
	return leaf_mats[k]

func palm_mesh(rng: RandomNumberGenerator) -> Array:
	var tr := SurfaceTool.new()
	tr.begin(Mesh.PRIMITIVE_TRIANGLES)
	var fr := SurfaceTool.new()
	fr.begin(Mesh.PRIMITIVE_TRIANGLES)
	var at := func(u: float) -> Vector3: return Vector3(1.5 * u * u, 6.4 * u - 0.3, 0.3 * sin(u * 2))
	for s in 11:
		var a: Vector3 = at.call(s / 11.0)
		var b: Vector3 = at.call((s + 1) / 11.0)
		for i in 7:
			var c0 := Vector3(cos(i * TAU / 7), 0, sin(i * TAU / 7))
			var c1 := Vector3(cos((i + 1) * TAU / 7), 0, sin((i + 1) * TAU / 7))
			var r0 := lerpf(0.25, 0.13, s / 11.0) * 1.1
			var r1 := lerpf(0.25, 0.13, (s + 1) / 11.0) * 0.95
			for q in [[a + c0 * r0, c0, i, 0], [b + c1 * r1, c1, i + 1, 1], [b + c0 * r1, c0, i, 1], [a + c0 * r0, c0, i, 0], [a + c1 * r0, c1, i + 1, 0], [b + c1 * r1, c1, i + 1, 1]]:
				tr.set_normal(q[1])
				tr.set_uv(Vector2(q[2] / 4.0, (s + q[3]) * 0.4))
				tr.set_uv2(Vector2.ZERO)
				tr.add_vertex(q[0])
	var tp: Vector3 = at.call(1.0)
	for l in 15:
		var an := l * 2.4
		var d := Vector3(cos(an), 0, sin(an))
		var side := Vector3(-d.z, 0, d.x)
		var rise := 0.2 + 0.8 * (l % 3) / 2.0
		var L := rng.randf_range(3.1, 3.9)
		var prev := []
		for s in 7:
			var u := s / 6.0
			var c := tp + d * L * u * (1 - 0.18 * u) + Vector3(0, rise * 1.5 * u - (1.3 + 0.9 * rise) * u * u * 1.15, 0)
			var cur := [c - side * 0.62 + Vector3(0, -0.26, 0), c, c + side * 0.62 + Vector3(0, -0.26, 0)]
			if s > 0:
				for e in 2:
					for q in [[prev[e], (s - 1) / 6.0, e * 0.5], [cur[e], u, e * 0.5], [cur[e + 1], u, e * 0.5 + 0.5], [prev[e], (s - 1) / 6.0, e * 0.5], [cur[e + 1], u, e * 0.5 + 0.5], [prev[e + 1], (s - 1) / 6.0, e * 0.5 + 0.5]]:
						fr.set_normal((Vector3(0, 1, 0) + side * (-0.7 if e == 0 else 0.7) + d * 0.3 * u).normalized())
						fr.set_uv(Vector2(q[1], q[2]))
						fr.set_color(Color(0.55 + 0.35 * rise, 0.4 + 2.2 * u, 0))
						fr.add_vertex(q[0])
			prev = cur
	return [tr.commit(), fr.commit()]

func near_far(mesh: Mesh, xs: Array, mat: Material, reach: float, shadow := true) -> void:
	# visibility ranges measure from the middle of each group, so centre the group on its members
	var c := Vector3.ZERO
	for x3 in xs:
		c += x3.origin
	c /= xs.size()
	var moved := []
	for x3 in xs:
		moved.append(Transform3D(x3.basis, x3.origin - c))
	var m := many(mesh, moved, mat, reach, shadow)
	m.position = c

func make_fx() -> void:
	dome = MeshInstance3D.new()
	wave = MeshInstance3D.new()
	for q in [[dome, Color(1.0, 0.45, 0.5)], [wave, Color(0.35, 0.85, 1.0)]]:
		var sm := SphereMesh.new()
		sm.radius = 1
		sm.height = 2
		q[0].mesh = sm
		var m := ShaderMaterial.new()
		m.shader = shader("shader_type spatial;\nrender_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;\nuniform vec3 col:source_color; uniform float k=1.;\nvoid fragment(){ float f=pow(1.-abs(dot(normalize(NORMAL),normalize(VIEW))),2.2); float h=smoothstep(.86,1.,sin(UV.x*70.)*sin(UV.y*46.+TIME*2.)); ALBEDO=col*(f*1.3+h*.35)*k; }")
		m.set_shader_parameter("col", q[1])
		q[0].material_override = m
		q[0].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		q[0].hide()
		add_child(q[0])
	swing = MeshInstance3D.new()
	swing.mesh = ImmediateMesh.new()
	var sm2 := StandardMaterial3D.new()
	sm2.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sm2.vertex_color_use_as_albedo = true
	sm2.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm2.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	sm2.cull_mode = BaseMaterial3D.CULL_DISABLED
	swing.material_override = sm2
	add_child(swing)
	for i in 60:
		var b := MeshInstance3D.new()
		var q := SphereMesh.new()
		q.radius = 0.045
		q.height = 0.09
		q.radial_segments = 6
		q.rings = 3
		b.mesh = q
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		b.material_override = m
		b.hide()
		add_child(b)
		bursts.append([b, Vector3.ZERO, 0.0])
	motes = CPUParticles3D.new()
	var s2 := SphereMesh.new()
	s2.radius = 0.02
	s2.height = 0.04
	s2.radial_segments = 6
	s2.rings = 3
	motes.mesh = s2
	var mm := StandardMaterial3D.new()
	mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	motes.material_override = mm
	motes.amount = 70
	motes.lifetime = 6
	motes.preprocess = 6
	motes.local_coords = false
	motes.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	motes.emission_box_extents = Vector3(14, 3, 14)
	motes.gravity = Vector3(-0.05, 0.03, 0)
	motes.initial_velocity_max = 0.25
	motes.spread = 180
	motes.scale_amount_curve = curve([[0, 0], [0.5, 1], [1, 0]])
	add_child(motes)
	beam = MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 0.5
	bm.bottom_radius = 16.0
	bm.height = 220
	bm.radial_segments = 24
	bm.cap_top = false
	bm.cap_bottom = false
	beam.mesh = bm
	var bt := ShaderMaterial.new()
	bt.shader = shader("shader_type spatial;\nrender_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;\nuniform float on=0.;\nvarying float far;\nvoid vertex(){ far=1.-(VERTEX.y/220.+.5); }\nvoid fragment(){ float e=pow(abs(dot(normalize(NORMAL),normalize(VIEW))),2.2); ALBEDO=vec3(1.,.88,.62)*e*pow(1.-clamp(far,0.,1.),1.8)*.45*on; }")
	beam.material_override = bt
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(beam)

func burst(p: Vector3, k: int, c: Color, sp := 4.0) -> void:
	for b in bursts:
		if k <= 0:
			return
		if b[2] <= 0:
			b[0].position = p
			b[0].material_override.albedo_color = c
			b[0].show()
			b[1] = Vector3(randfn(0, 1), randf_range(0.1, 1.4), randfn(0, 1)) * sp * randf_range(0.4, 1)
			b[2] = randf_range(0.35, 0.8)
			k -= 1

# ------------------------------------------------------------ time and light

func paint_time() -> void:
	super.paint_time()
	if solid_mat:
		solid_mat.set_shader_parameter("tod", tod)
	var a := lerpf(-0.7, 1.9, smoothstep(0.0, 0.66, tod))
	var el := lerpf(0.95, -0.03, smoothstep(0.12, 0.64, tod))
	var sd := Vector3(-sin(a) * cos(el), sin(el), cos(a) * cos(el)).normalized()
	var me := lerpf(-0.1, 0.62, smoothstep(0.66, 0.98, tod))
	var maz: float = MOON_AT.get(id, 0.9)
	var md := Vector3(sin(maz + 2.2) * 0.8, 0.62, cos(maz + 2.2) * 0.8).normalized()
	var mv := Vector3(sin(maz) * cos(me * 0.62), sin(me * 0.62), cos(maz) * cos(me * 0.62)).normalized()
	var use_sun := tod < 0.67
	var d := sd if use_sun else md
	var hold := Vector3(d.x, maxf(d.y, 0.16), d.z).normalized()
	sun.basis = Basis.looking_at(-hold, Vector3.UP)
	sun.light_energy *= 0.25 + 0.75 * smoothstep(0.0, 0.05, absf(tod - 0.67))
	if level >= 3:                  # without shadows the engine adds the light more weakly: give it back
		sun.light_energy *= 2.6
	sun.directional_shadow_max_distance = [52.0, 42.0, 32.0, 10.0, 10.0][level]
	sky.set_shader_parameter("sund", sd)
	sky.set_shader_parameter("moond", mv)
	var i := 0
	while i < DAY.size() - 2 and tod > DAY[i + 1][0]:
		i += 1
	var k := clampf((tod - DAY[i][0]) / (DAY[i + 1][0] - DAY[i][0]), 0, 1)
	sky.set_shader_parameter("hi", Color(DAY[i][8]).lerp(Color(DAY[i + 1][8]), k))
	sky.set_shader_parameter("lo", Color(DAY[i][9]).lerp(Color(DAY[i + 1][9]), k))
	sea.set_shader_parameter("orb", d if use_sun else mv)
	sea.set_shader_parameter("glowc", sun.light_color)
	env.fog_density = (0.0011 + 0.0011 * smoothstep(0.7, 1.0, tod)) * look.fog
	night_tint()

func feed_lamps() -> void:
	var best := []
	for l in lamps:
		if l.on >= 0 and tod <= l.on:
			continue
		var dd: float = l.p.distance_squared_to(pos)
		if dd < 3600:
			best.append([dd, l])
	best.sort_custom(func(a, b): return a[0] < b[0])
	var most: int = [10, 8, 6, 5, 4][level]
	for i in 14:
		if i < best.size() and i < most:
			var l: Dictionary = best[i][1]
			var f: float = (1.0 if l.on < 0 else smoothstep(l.on, l.on + 0.012, tod)) * l.k * (0.93 + 0.07 * sin(t * 7 + l.s) * sin(t * 11.3 + l.s))
			if best.size() > most:
				f *= smoothstep(sqrt(best[most][0]), sqrt(best[most][0]) * 0.8, sqrt(best[i][0]))
			lamp_img.set_pixel(i, 0, Color(l.p.x, l.p.y, l.p.z, l.r))
			lamp_img.set_pixel(i, 1, Color(l.c.r, l.c.g, l.c.b, maxf(f, 0.011)))
		else:
			lamp_img.set_pixel(i, 1, Color(0, 0, 0, 0))
	lamp_tex.update(lamp_img)


# ------------------------------------------------------------ camera

func orbit(dt: float, snap := false) -> void:
	var l: Vector2 = hud.look if hud else Vector2.ZERO
	if hud:
		hud.look = Vector2.ZERO
	var sens := 0.0052 if hud and hud.touch else 0.0026
	sens *= [0.62, 1.0, 1.55][clampi(int(Game.data.turn), 0, 2)]
	cam_yaw -= l.x * sens
	cam_pitch = clampf(cam_pitch + l.y * sens, -0.55, 1.3)
	if hud and hud.zoom != 0.0:
		zoom_to = clampf(zoom_to * exp(hud.zoom), 1.9, 10.0)
		hud.zoom = 0.0
	if not quiet:
		cam_dist = lerpf(cam_dist, zoom_to, 1 - exp(-10 * dt))
	if extra_cam != Vector3.ZERO:
		cam.position = cam.position.lerp(extra_cam, 1 - exp(-1.6 * dt))
		cam.look_at(look_at_)
		return
	var fwd := Vector3(sin(cam_yaw), 0, cos(cam_yaw))
	var right := fwd.cross(Vector3.UP)
	var eye := pos + Vector3(0, 1.22 if hero.human else 1.52, 0) + right * 0.34
	var back := (-fwd * cos(cam_pitch) + Vector3(0, sin(cam_pitch), 0))
	var dist := cam_dist * (0.62 if room == "house" else (0.78 if room == "hall" else 1.0)) + (1.2 if fighting() else 0.0) * danger + (3.4 if boss_on else 0.0) + (1.8 if not riding.is_empty() else 0.0)
	for i in 12:
		var q := eye + back * dist * (i + 1) / 12.0
		if (room == "" and q.y < hgt(q.x, q.z) + 0.3) or blocked(q):
			dist = maxf(0.9, dist * i / 12.0)
			break
	var want := eye + back * dist
	if room == "":
		want.y = maxf(want.y, maxf(hgt(want.x, want.z), 0.0) + 0.3)
	if room == "house":
		want.y = minf(want.y, home_at.y + 2.75)
	elif room == "hall":
		want.y = minf(want.y, halls.ceiling_at(want) - 0.45)
	elif room == "delve":
		want.y = minf(want.y, Delve.AT.y + 4.7)
	cam_at = want if snap else cam_at.lerp(want, 1 - exp(-16 * dt))
	cam.position = cam_at
	cam.look_at(eye + fwd * 1.5 * cos(cam_pitch))
	if shake > 0:
		shake -= dt
		cam.h_offset = sin(t * 61) * shake * 0.09
		cam.v_offset = cos(t * 73) * shake * 0.09
	else:
		cam.h_offset = 0
		cam.v_offset = 0

func blocked(q: Vector3) -> bool:
	for s in boxes.get(Vector2i(int(floor(q.x / 12)), int(floor(q.z / 12))), []):
		if s[0] == "box" and q.y < s[6] and q.y > s[5]:
			var l := (Vector2(q.x, q.z) - (s[1] as Vector2)).rotated(s[4])
			if absf(l.x) < s[2] + 0.2 and absf(l.y) < s[3] + 0.2:
				return true
	return false

# ------------------------------------------------------------ every frame

## The top of a low thing (bench, crate, wall, stall) at a point, or far below if there is none.
func ledge_at(p: Vector3) -> float:
	var best := -99.0
	if room == "delve":
		return best
	var floor_y := hgt(p.x, p.z) if p.x < 1000 else ROOM.y
	for s in boxes.get(Vector2i(int(floor(p.x / 12)), int(floor(p.z / 12))), []):
		if s[6] - floor_y > 3.5 or s[6] < floor_y + 0.25:
			continue
		var d := Vector2(p.x, p.z) - (s[1] as Vector2)
		if s[0] == "cyl":
			if s[2] > 0.3 and d.length() < s[2] + 0.12:
				best = maxf(best, s[6])
		else:
			var l := d.rotated(s[4])
			if absf(l.x) < s[2] + 0.12 and absf(l.y) < s[3] + 0.12:
				best = maxf(best, s[6])
	return best


## What the traveller can stand on: everything top() knows, and low things too.
func stand(p: Vector3) -> float:
	var h := top(p)
	var l := ledge_at(p)
	return maxf(h, l) if p.y > l - 0.32 else h


## The striped parasol that carries you down slowly.
func open_canopy(open: bool, dt: float) -> void:
	if not canopy:
		if not open:
			return
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var add := func(q: Vector3, n2: Vector3, c: Color) -> void:
			st.set_normal(n2)
			st.set_color(c)
			st.add_vertex(q)
		for i in 10:
			var col := Color("e8502f") if i % 2 == 0 else Color("fff4dc")
			for r in 3:
				var P := []
				for q in [[i, r], [i + 1, r], [i + 1, r + 1], [i, r + 1]]:
					var a: float = q[0] * TAU / 10
					var u: float = q[1] / 3.0
					P.append(Vector3(cos(a) * 0.95 * u, 0.42 * (1 - u * u), sin(a) * 0.95 * u))
				for q in [0, 2, 1, 0, 3, 2]:
					add.call(P[q], (P[q] + Vector3(0, 0.5, 0)).normalized(), col)
		for i in 5:
			for q in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				var a: float = (i + q[0]) * TAU / 5
				add.call(Vector3(cos(a) * 0.018, lerpf(-0.75, 0.44, q[1]), sin(a) * 0.018), Vector3(cos(a), 0, sin(a)), Color("7a4a24"))
		canopy = MeshInstance3D.new()
		canopy.mesh = st.commit()
		var cm := StandardMaterial3D.new()
		cm.vertex_color_use_as_albedo = true
		cm.cull_mode = BaseMaterial3D.CULL_DISABLED
		cm.roughness = 0.9
		cm.emission_enabled = true          # light shines through the cloth
		cm.emission = Color(0.16, 0.10, 0.07)
		canopy.material_override = cm
		canopy.scale = Vector3.ZERO
		add_child(canopy)
	var k := move_toward(canopy.scale.x, 1.0 if open else 0.0, dt * 7)
	canopy.visible = k > 0.01
	canopy.scale = Vector3.ONE * maxf(k, 0.001)
	var hand: Vector3 = hero.parts["farmF"].to_global(hero.o.handF - hero.o.farmF) if hero.human else pos + Vector3(0, 1.3, 0)
	canopy.position = hand + Vector3(0, 0.62, 0)
	canopy.rotation = Vector3(0.10 * sin(t * 2.1), t * 0.5, 0.08 * cos(t * 1.7))


func step_hero(mv: Vector2, jump: bool, hit: bool, roll: bool, guard: bool, dt: float) -> void:
	var fwd := Vector3(sin(cam_yaw), 0, cos(cam_yaw))
	var dir := fwd * -mv.y + fwd.cross(Vector3.UP) * mv.x
	if stamina <= 1 and not winded:
		winded = true
		hud.say("Out of breath! Slow down until the bar fills up.", 2.2)
	elif winded and stamina >= 50:
		winded = false
	var sprint := down(KEY_SHIFT, "sprint") and not winded and dir.length() > 0.3 and act == ""
	act_t += dt
	safe = maxf(0, safe - dt)
	shield = maxf(0, shield - dt)
	var speed := (SPRINT if sprint else HERO_SPEED) * perk("fast", 1.12)
	if not riding.is_empty():
		speed = riding.speed * perk("fast", 1.08)
		sprint = false
	if chill_t > 0:
		speed *= 0.55
	if fury_t > 0:
		speed *= 1.3
	if has_gift("swift"):
		speed *= 1.55 if riding.is_empty() else 1.3
	if swim:
		speed *= 0.5
	if guard:
		speed *= 0.4
	stamina = clampf(stamina + dt * (-10.0 * perk("breath", 0.6) if sprint and not swim else ((13.0 if winded else 20.0) if act == "" and not guard and not gliding else 6.0)), 0, 100)
	var want := dir * speed
	if act == "roll":
		hero.spin = TAU * smoothstep(0, 0.5, act_t)
		hero.pose("tuck")
		want = Vector3(cos(hero.heading), 0, -sin(hero.heading)) * lerpf(10.5, 5.0, act_t / 0.5)
		if act_t > 0.5:
			act = ""
			hero.spin = 0
	elif act in ["a1", "a2", "a3"]:
		var w: Array = {"a1": [0.11, 0.12, 0.2, 12.0], "a2": [0.12, 0.13, 0.22, 13.0], "a3": [0.19, 0.15, 0.38, 22.0]}[act].duplicate()
		for wi in 3:
			w[wi] /= arm.speed
		w[3] *= arm.power * perk("strong", 1.15) * (1.0 + 0.12 * Game.data.up.power) * (1.0 + 0.06 * int(Game.data.stones.might)) * (1.5 if fury_t > 0 else 1.0)
		hero.pose(act + ("w" if act_t < w[0] else ""))
		want = Vector3(cos(hero.heading), 0, -sin(hero.heading)) * (3.6 if act_t > w[0] and act_t < w[0] + 0.12 else 0.4)
		if act_t > w[0]:
			if not struck:
				struck = true
				Game.play("slash", randf_range(0.9, 1.12))
			if act_t < w[0] + w[1]:
				strike(w[3])
		if act_t > w[0] + w[1] + (0.03 if queued else w[2]):
			if queued and act != "a3" and stamina > 8:
				swing_start("a2" if act == "a1" else "a3", dir)
			else:
				act = ""
	elif act == "hurt":
		hero.pose("hurt")
		want = vel * 0.9
		if act_t > 0.38:
			act = ""
	elif act == "cast":
		want = Vector3.ZERO
		hero.power = sin(PI * clampf(act_t / 0.7, 0, 1))
		if act_t > 0.7:
			act = ""
			hero.power = 0
	if hit and act in ["a1", "a2"]:
		queued = true
	if act == "" and not swim:
		if hit and stamina > 8:
			swing_start("a1", dir)
		elif roll and on_ground and stamina > 18:
			act = "roll"
			act_t = 0
			stamina -= 20
			safe = 0.36
			if dir.length() > 0.2:
				hero.heading = atan2(-dir.z, dir.x)
				hero.rotation.y = hero.heading
			Game.play("jump", 0.8)
	want *= boost
	var acc := (34.0 if on_ground else 17.0) if riding.is_empty() else (20.0 if on_ground else 8.0)
	vel.x = move_toward(vel.x, want.x, acc * dt)
	vel.z = move_toward(vel.z, want.z, acc * dt)
	air_t = 0.0 if on_ground or swim else air_t + dt
	jump_t = 0.14 if jump else jump_t - dt            # a jump pressed a moment too early still counts
	if air_t == 0:
		air_jumps = 1
	if jump_t > 0 and act in ["", "a1", "a2"]:
		if on_ground or swim or (air_t < 0.12 and vel.y <= 0):
			vel.y = 7.4 * perk("jump", 1.14) if not swim else 4.6
			on_ground = false
			air_t = 0.2
			jump_t = 0
			act = ""
			Game.play("jump")
		elif air_jumps > 0 and riding.is_empty():
			air_jumps -= 1
			jump_t = 0
			vel.y = 7.0 * perk("jump", 1.14)
			burst(pos + Vector3(0, 0.1, 0), 7, Color(1.6, 1.5, 1.1), 2)
			Game.play("jump", 1.28)
	vel.y -= (17.5 if room == "" or id != "maldives" else 7.0) * dt
	# hold the jump button while falling and the parasol opens
	gliding = down(KEY_SPACE, "jump") and vel.y < -1.4 and air_t > 0.32 and riding.is_empty() and room == "" and act == "" and not swim and not winded and stamina > 1
	if gliding:
		vel.y = lerpf(vel.y + 17.5 * dt, -1.9, 1 - exp(-9 * dt))
		stamina = maxf(0, stamina - dt * 13)
	open_canopy(gliding, dt)
	var p := pos + Vector3(vel.x, 0, vel.z) * dt
	# too steep to climb: slide along instead
	var h0 := stand(pos)
	var nr := slope(p.x, p.z)
	var decked := h0 > hgt(pos.x, pos.z) + 0.15
	if room == "" and nr.y < 0.64 and not decked and hgt(p.x, p.z) > pos.y - 0.6 and pos.y > -0.5:
		var dn := Vector3(nr.x, 0, nr.z).normalized()
		var into := Vector3(vel.x, 0, vel.z).dot(-dn)
		if into > 0:
			p += dn * into * dt * 1.05
		p += dn * 2.6 * dt * (0.64 - nr.y) * 4
	p = push(p, 0.34)
	if room == "" and not swim and slab(p) and not slab(pos):
		if not slab(Vector3(p.x, p.y, pos.z)):
			p.z = pos.z
		elif not slab(Vector3(pos.x, p.y, p.z)):
			p.x = pos.x
		else:
			p = Vector3(pos.x, p.y, pos.z)
	if not on_ground and vel.y < 4.0 and dir.length() > 0.3:       # pull yourself up on low walls, crates and stalls
		var ledge := ledge_at(p + dir.normalized() * 0.55)
		if ledge > pos.y + 0.05 and ledge < pos.y + 1.25:
			vel.y = sqrt(35.0 * (ledge - pos.y + 0.30))
			air_jumps = 1
	if room == "":
		p.x = clampf(p.x, -446, 446)
		p.z = clampf(p.z, -446, 446)
		if boss_on:
			p = keep_in(p)
	var g := stand(Vector3(p.x, pos.y, p.z))
	for r in decks_round:
		var rr = Vector2(p.x - r[0].x, p.z - r[0].y).length() / r[1]
		if rr < 1:
			var y2: float = r[2] - 1.25 * rr * rr
			if y2 < pos.y + 0.75:
				g = maxf(g, y2)
			elif y2 > g + 0.9:
				var o = (Vector2(p.x, p.z) - (r[0] as Vector2)).normalized() * r[1]
				p.x = r[0].x + o.x
				p.z = r[0].y + o.y
	if not riding.is_empty() and g < -0.95:
		get_off()
	var float_y := -1.05 + 0.05 * sin(t * 2)
	swim = room == "" and g < float_y and pos.y < float_y + 0.35
	if swim:
		g = float_y
	p.y = pos.y + vel.y * dt
	if p.y <= g or (on_ground and vel.y <= 0 and p.y - g < 0.42 and not swim):
		if vel.y < -15:
			hurt((-vel.y - 15) * 5, p, true)
		if vel.y < -5:
			foot_sound(1.0)
		p.y = g if p.y <= g else lerpf(p.y, g, minf(1, dt * 26))
		vel.y = 0
		on_ground = true
	else:
		on_ground = false
	pos = p
	x = pos.x
	hero.position = pos
	var flat := Vector2(vel.x, vel.z).length()
	hero.speed = flat
	hero.vy = vel.y
	hero.grounded = on_ground or swim
	if act == "" and flat > 0.4 and dir.length() > 0.1:
		hero.heading = atan2(-dir.z, dir.x)
	if act == "" and not posing:
		if not riding.is_empty():
			ride_pose(dt, flat)
		elif swim:
			hero.phase += dt * 5
			hero.stride(0.6)
			hero.goal[0] = 62
		elif not on_ground:
			hero.pose("glide" if gliding else ("up" if vel.y > 0 else "fall"))
		elif guard:
			hero.pose("block")
			var f = nearest(6)
			if f:
				hero.heading = atan2(-(f.p.z - pos.z), f.p.x - pos.x)
		elif flat > 0.4:
			var amp := clampf((flat - 1.5) / 5.0, 0, 1)
			hero.phase += dt * flat / lerpf(0.2, 0.44, amp)
			hero.stride(amp)
			var f2 := int(floor((hero.phase + 0.6) / PI))
			if f2 != foot:
				foot = f2
				foot_sound(lerpf(0.5, 1.0, amp))
		else:
			hero.pose("guard" if fighting() and danger > 0.2 else "idle")
	hero.mat.set_shader_parameter("aura", hero.power)
	hero.apply(dt, 28.0 if act.begins_with("a") else 14.0)
	var bl: StandardMaterial3D = hero.blade.material_override
	bl.albedo_color.a = lerpf(bl.albedo_color.a, 0.0 if weapon != "" else (0.95 if act in ["a1", "a2"] else 0.0), 0.35)
	hero.blade.visible = bl.albedo_color.a > 0.02

func hurt(d: float, from: Vector3, fall_hurt := false) -> void:
	if (safe > 0 and not fall_hurt) or busy:
		return
	if shield > 0 and not fall_hurt:
		Game.play("pulse", 1.4)
		safe = 0.3
		return
	hp -= d * perk("tough", 0.85)
	hits_taken += 1
	get_off()
	safe = 0.75
	hud.red = 0.9
	shake = maxf(shake, 0.55)
	freeze_t = 0.07
	Game.play("hurt", 0.85)
	if not fall_hurt:
		act = "hurt"
		act_t = 0
		hero.spin = 0
		var v := pos - from
		v.y = 0
		vel = v.normalized() * 6 + Vector3(0, 2.5, 0)
	if hp <= 0:
		fall_down()

func fx(dt: float) -> void:
	for b in bursts:
		if b[2] > 0:
			b[2] -= dt
			b[1].y -= 9 * dt
			b[0].position += b[1] * dt
			b[0].scale = Vector3.ONE * clampf(b[2] * 2.4, 0.1, 1)
			if b[2] <= 0:
				b[0].hide()
	wave_t += dt
	wave.visible = wave_t < 0.7
	if wave.visible:
		wave.scale = Vector3.ONE * (1 + 11 * smoothstep(0, 0.7, wave_t))
		wave.material_override.set_shader_parameter("k", 1 - wave_t / 0.7)
	dome.visible = shield > 0
	dome.position = pos + Vector3(0, 0.95, 0)
	dome.scale = Vector3.ONE * 1.35
	dome.material_override.set_shader_parameter("k", minf(1, shield) * (0.8 + 0.2 * sin(t * 8)))
	if shock_at.size() == 3:
		shock_at[2] += dt * 45
		sea.set_shader_parameter("shock", Vector3(shock_at[0], shock_at[1], shock_at[2]))
		if shock_at[2] > 260:
			shock_at = []
			sea.set_shader_parameter("shock", Vector3(0, 0, -1))
	var im: ImmediateMesh = swing.mesh
	im.clear_surfaces()
	if act in ["a1", "a2"] and struck and act_t < 0.42:
		trail_pts.append([hero.parts["farmF"].to_global(Vector3(3, -138, 0) * 0.0085), hero.parts["farmF"].to_global(Vector3(2, -52, 0) * 0.0085), 0.0])
	elif act == "a3" and struck and act_t < 0.5:
		trail_pts.append([hero.parts["footF"].to_global(Vector3(10, -8, 0) * 0.0085), hero.parts["thighF"].to_global(Vector3(0, -30, 0) * 0.0085), 0.0])
	for q in trail_pts:
		q[2] += dt
	trail_pts = trail_pts.filter(func(q): return q[2] < 0.16)
	if trail_pts.size() > 1:
		im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in range(1, trail_pts.size()):
			var a: Array = trail_pts[i - 1]
			var b: Array = trail_pts[i]
			var ca := Color(0.45, 1.3, 1.7, 0.7 * (1 - a[2] / 0.16))
			var cb := Color(0.45, 1.3, 1.7, 0.7 * (1 - b[2] / 0.16))
			for v in [[a[0], ca], [b[0], cb], [b[1], Color(0.1, 0.3, 0.9, 0)], [a[0], ca], [b[1], Color(0.1, 0.3, 0.9, 0)], [a[1], Color(0.1, 0.3, 0.9, 0)]]:
				im.surface_set_color(v[1])
				im.surface_add_vertex(v[0])
		im.surface_end()

func hud_gem(o: Control, p: Vector2, k: float, c: Color) -> void:
	o.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -k - 2), p + Vector2(k + 2, 0), p + Vector2(0, k + 2), p + Vector2(-k - 2, 0)]), Color(0, 0, 0.03, 0.75))
	o.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -k), p + Vector2(k, 0), p + Vector2(0, k), p + Vector2(-k, 0)]), c)

# ============================================================ the shared rules of every place

const Beast := preload("res://scripts/beast.gd")
const Boss := preload("res://scripts/boss.gd")
const Lore := preload("res://scripts/lore.gd")
const Delve := preload("res://scripts/delve.gd")
const Halls := preload("res://scripts/halls.gd")
var halls                      # the calm rooms of a great building
const Genie := preload("res://scripts/genie.gd")
const ROOM := Vector3(2000, 60, 0)
var id := "maldives"
var P := {}                    # this place's saved progress
var rng := RandomNumberGenerator.new()
var plats := {}
var nav := AStarGrid2D.new()
var item_mesh := {}
var tools := {}                # prefabs from kit_common, placed while playing
var finds := []
var guides := []
var errand := {}
var escort := {}
var coin_mm: MultiMeshInstance3D
var coin_grid := {}
var gem_nodes := []
var drops := []
var trials := []
var delve                      # the great building you can explore from the inside
var genie                      # lives in the lamp of Baghdad
var lodes := []                # hidden stones out in the open
var relic_cool := 0.0
var chill_t := 0.0             # frozen by a monster: you walk slowly
var venom_t := 0.0
var fury_t := 0.0
var bloom := {}
var twin := {}
var past := []                 # health of the last seconds, for Turn Back Time
var past_t := 0.0
var room := ""
var room_from := Vector3.ZERO
var room_chest := {}
var weapon := ""
var arm := {"power": 1.0, "reach": 0.0, "speed": 1.0, "special": ""}
var boost := 1.0
var hits_taken := 0
var boss: Node3D
var boss_on := false
var look := {"fog": 1.0}
var weather: CPUParticles3D
var shots := []
var marks := []
var seekers := []
var decoy := {}
var slow_t := 0.0
var burn_t := 0.0
var peeks := []
var pal: Node3D                # the little Night Keeper, once it is your friend
var hurry := 0.0
var follow := false
var flat := {}                 # painted one-piece models, for use inside the great buildings
const KEEP := ["urnA", "jars", "pharaoh_s", "jaguar_s", "statue", "foxstatue", "toys"]
var spin_mat: ShaderMaterial
var gem_mat: ShaderMaterial
var coins_here := 0
var snacks := 3
var food := 100.0               # the food bar: full lasts ten minutes, in every level
var food_t := 0.0               # seconds until the next reminder
var food_step := 0
const FOOD_TIME := 600.0
var quiet := false             # tests switch the talking off

func perk(k: String, v: float) -> float:
	return v if Lore.HEROES[Game.data.hero].perk == k else 1.0

var N := {}                    # the exact moment you left, restored when you come back
var taken := []                # coins already picked up in this visit
var awake := false             # everything is restored, so saving is safe
var save_t := 0.0
var paint_t := 0.0
var lit_end := -1.0
var lit_room := ""
var lamp_t := 0
var level := 0                 # picture quality: 0 best .. 3 fastest
var slow_n := 0
var fps_t := -4.0
var crowd_near: ShaderMaterial
var crowd_far: ShaderMaterial
var pausing := false
var diary_on := false
var show_help := false
var todo_t := 0.0
var was_locked := false
const Rides := preload("res://scripts/rides.gd")
var rides := []                # bicycles and scooters standing around
var riding := {}               # the one you sit on
var mine := {}                 # the last one you rode: V calls it
var ride_at := Vector3.ZERO
var ride_t := 0.0
var steer_a := 0.0
var gifts := {}                # charm -> seconds left
var charms := []               # [node, kind, spot, wait]
var charm_mat: ShaderMaterial
var lead_on := {}

func _ready() -> void:
	id = Game.data.place
	P = Game.place_data(id)
	N = P.get("now", {})
	Game.data.where = "place"
	home_at = HOUSES
	taken = N.get("coins", [])
	rng.seed = 5
	kit = {}
	var dir := W + id + "/"
	W0 = JSON.parse_string(FileAccess.get_file_as_string(dir + "place.json"))
	n = int(W0.n)
	step = W0.step
	half = W0.half
	var raw := FileAccess.get_file_as_bytes(dir + "height.bin")
	hmap.resize(n * n)
	for i in n * n:
		hmap[i] = raw.decode_u16(i * 2) * 0.005 - 40.0
	splat = (load(dir + "splat.png") as Texture2D).get_image()
	if splat.is_compressed():
		splat.decompress()
	map_tex = load(dir + "map.jpg") if ResourceLoader.exists(dir + "map.jpg") else null
	lamp_img = Image.create(14, 2, false, Image.FORMAT_RGBAF)
	lamp_tex = ImageTexture.create_from_image(lamp_img)
	RenderingServer.global_shader_parameter_set("lamps_g", lamp_tex)
	look = Lore.LOOK[W0.night]
	make_light()
	env.adjustment_saturation = 1.02
	env.adjustment_contrast = 1.03
	big_sky()
	sky.set_shader_parameter("aurora", float(look.get("aurora", 0.0)))
	make_terrain()
	big_sea()
	clocked("land")
	load_kits()
	clocked("kits")
	make_nav()
	clocked("nav")
	grow()
	make_magic()
	clocked("plants")
	cast()
	make_sound()
	make_fx()
	make_more_fx()
	scatter_money()
	set_finds()
	set_trials()
	cam = Camera3D.new()
	cam.fov = 62
	cam.near = 0.12
	cam.far = 2600
	add_child(cam)
	cam.make_current()
	hud = Hud.new()
	hud.vignette = 0.14
	hud.powers = Lore.POWERS[id]
	hud.boss_name = Lore.BOSS[W0.boss].name
	add_child(hud)
	overlay = Control.new()
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.draw.connect(draw_overlay)
	pos = Vector3(W0.start[0], 0, W0.start[1])
	pos.y = top(Vector3(pos.x, 200, pos.z) if false else Vector3(pos.x, hgt(pos.x, pos.z) + 1, pos.z))
	cam_yaw = PI - float(W0.yaw) if false else float(W0.yaw) + PI
	hero.heading = cam_yaw - PI / 2
	checkpoint = pos
	hp = max_hp()
	delve = Delve.new()
	add_child(delve)
	delve.setup(self, id)
	delve.doorway()
	halls = Halls.new()
	add_child(halls)
	if not halls.setup(self):
		halls.queue_free()
		halls = null
	else:
		halls.welcome()
	set_stones()
	genie = Genie.new()
	genie.g = self
	add_child(genie)
	best_weapon()
	orbit(1.0, true)
	if P.stage > 0:
		wake_night()
	make_doors()
	place_rides()
	place_charms()
	restore()
	show_relic()
	set_quality()
	paint_time()
	if DisplayServer.get_name() != "headless" and not hud.touch:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	clocked("rest")
	begin()

var clock0 := Time.get_ticks_msec()
func clocked(w: String) -> void:
	if OS.has_environment("SOUVENIR_CLOCK"):
		print(w, " ", Time.get_ticks_msec() - clock0, " ms")
	clock0 = Time.get_ticks_msec()

func max_hp() -> float:
	return 100.0 + 15.0 * Game.data.up.heart + 8.0 * int(Game.data.stones.life)

## Fighting is possible at night, and always inside the great buildings.
func fighting() -> bool:
	return is_night or room == "delve"

func begin() -> void:
	var c: int = Lore.ORDER.find(id) + 1
	if P.stage == 0:
		hud.title(W0.name, "%s     Level %d - Day" % [W0.sub, c * 3 - 2], 3.6 if N.is_empty() else 2.0)
	else:
		hud.title("MIDNIGHT", "%s     Level %d" % [W0.sub, c * 3 - 2 + P.stage], 3.2)
	await get_tree().create_timer(0.1 if quiet else 2.0).timeout
	busy = false
	awake = true
	aim_goal()
	if N.get("delve", false):
		var p := Vector3(N.x, N.y, N.z)
		var yw := float(N.yaw)
		await delve.enter(p)
		cam_yaw = yw
		orbit(1.0, true)
	elif N.get("room", false):
		var p := Vector3(N.x, N.y, N.z)
		var yw := float(N.yaw)
		await enter_room()
		pos = p
		cam_yaw = yw
		orbit(1.0, true)
	elif N.is_empty() and not quiet:
		show_help = true
	if false:
		hud.say("Somewhere here hide 3 souvenirs. Talk to people, read old stones and look around. %s" % ("Your diary keeps every clue." if hud.touch else "Press Tab to open your diary."), 7.0)

## Writes down the exact moment: where you stand, what you carry, what is half done.
func remember() -> void:
	if leaving or not awake:
		return
	var at := checkpoint if boss_on or hp <= 0 else pos
	N = {"x": at.x, "y": at.y, "z": at.z, "yaw": cam_yaw, "pitch": cam_pitch, "head": hero.heading, "hp": hp if hp > 0 and not boss_on else max_hp(), "en": energy, "clock": day_clock, "snacks": snacks, "food": food, "weapon": weapon, "coins": taken, "room": room != "" and room != "house" and room != "delve" and room != "hall" and not boss_on, "delve": room == "delve", "here": coins_here, "falls": fallen, "stage": P.stage}
	if room in ["house", "hall"]:
		N.x = room_from.x
		N.y = room_from.y
		N.z = room_from.z
		N.yaw = house_yaw if room == "house" else halls.door.yaw
	N.gifts = gifts
	N.rides = rides.map(func(r): return [r.n.position.x, r.n.position.y, r.n.position.z, r.n.rotation.y])
	N.riding = rides.find(riding) if not riding.is_empty() and not boss_on and room == "" else -1
	N.mine = rides.find(mine) if not mine.is_empty() else -1
	if N.room or N.delve:
		N.door = [room_from.x, room_from.z]
	if not errand.is_empty():
		N.errand = {"id": errand.q.f.id, "got": range(errand.things.size()).filter(func(i): return not errand.things[i].visible) if errand.things.size() > 0 else range(errand.got)}
	if not escort.is_empty() and escort.q.n:
		N.escort = {"id": escort.q.f.id, "at": [escort.q.n.position.x, escort.q.n.position.z]}
	if is_night:
		N.dead = range(W0.foes.size()).filter(func(i): return i < foes.size() and foes[i].dead)
		N.bits = []
		for q in trials:
			N.bits.append(range(q.bits.size()).filter(func(i): return q.kind != "order" and q.bits[i].lit))
		N.rounds = trials.map(func(q): return q.get("round", 0))
	P.now = N
	Game.data.place = id
	Game.save_game()

func restore() -> void:
	if N.is_empty():
		if Game.testing and P.stage == 2:      # the test page puts you down in front of the boss
			var A := Vector3(W0.arena[0], 0, W0.arena[1])
			var way_ := Vector3(pos.x - A.x, 0, pos.z - A.z).normalized()
			for k in [0.55, 0.4, 0.25, 0.1]:
				var q: Vector3 = A + way_ * float(W0.arena[2]) * k
				q.y = top(Vector3(q.x, hgt(q.x, q.z) + 3, q.z))
				q = push(q, 0.45)
				if q.y > -0.4:
					pos = q
					break
			checkpoint = pos
			cam_yaw = atan2(A.x - pos.x, A.z - pos.z)
			orbit(1.0, true)
		return
	day_clock = float(N.clock)
	coins_here = int(N.here)
	fallen = int(N.falls)
	if not is_night:
		tod_goal = minf(0.50, day_clock / 900.0 * 0.50)
		tod = tod_goal
	if int(N.stage) == P.stage:
		pos = Vector3(N.x, N.y, N.z)
		if N.room or N.get("delve", false):
			pos = Vector3(N.door[0], 0, N.door[1])
			pos.y = top(Vector3(pos.x, hgt(pos.x, pos.z) + 1, pos.z))
		cam_yaw = float(N.yaw)
		cam_pitch = float(N.pitch)
		hero.heading = float(N.head)
		hero.rotation.y = hero.heading
		hp = clampf(float(N.hp), 1.0, max_hp())
		energy = float(N.en)
		snacks = int(N.snacks)
		food = clampf(float(N.get("food", 100.0)), 0, 100)
		if N.weapon in weapons_here():
			wield(N.weapon)
	checkpoint = Vector3(pos)
	for k in N.get("gifts", {}):
		gifts[k] = float(N.gifts[k])
	if N.get("rides", []).size() == rides.size() and rides.size() > 0:
		for i in rides.size():
			var a: Array = N.rides[i]
			rides[i].n.position = Vector3(a[0], a[1], a[2])
			rides[i].n.rotation.y = float(a[3])
		if int(N.mine) >= 0:
			mine = rides[int(N.mine)]
		if int(N.riding) >= 0 and int(N.stage) == P.stage and not N.room and not N.get("delve", false):
			get_on(rides[int(N.riding)])
	for q in guides:
		if N.has("errand") and N.errand.id == q.f.id and not have(q.f.id) and not is_night:
			begin_errand(q, N.errand.got)
		if N.has("escort") and N.escort.id == q.f.id and not have(q.f.id) and not is_night:
			var a: Array = N.escort.at
			q.p = Vector3(a[0], top(Vector3(a[0], hgt(a[0], a[1]) + 1, a[1])), a[1])
			lead_on = q
	if is_night and N.has("bits"):
		for i in trials.size():
			var q: Dictionary = trials[i]
			if q.done or i >= N.bits.size():
				continue
			q.round = int(N.rounds[i])
			for j in N.bits[i]:
				if q.kind == "fires":
					light_fire(q.bits[int(j)])
				q.bits[int(j)].lit = true
				q.got += 1
		for i in N.dead:
			foes[int(i)].dead = true
			foes[int(i)].t = 9.0
	grass_at = Vector3.INF
	orbit(1.0, true)

func _notification(what: int) -> void:
	if what in [NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_GO_BACK_REQUEST]:
		remember()

# ------------------------------------------------------------ bikes and scooters

## The nearest free ground around a point, away from walls and water.
func set_stones() -> void:
	var J: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(W + "delve.json"))
	if not P.has("stones"):
		P.stones = []
	for i in J.stones[id].size():
		var q: Array = J.stones[id][i]
		var p := Vector3(q[0], 0, q[1])
		p.y = top(Vector3(p.x, hgt(p.x, p.z) + 1, p.z))
		var e := {"p": p, "i": i, "words": q[2], "n": null, "kind": delve.stone_kind(i)}
		if not i in P.stones:
			e.n = stone_at(p + Vector3(0, 1.0, 0), e.kind)
		lodes.append(e)

func stone_at(p: Vector3, kind: String) -> MeshInstance3D:
	var m := thing("i_crystal", p, 1.7)
	shine(m, Color(Lore.STONES[kind][2]), 0.8)
	return m

func take_stone(kind: String) -> void:
	Game.data.stones[kind] = int(Game.data.stones[kind]) + 1
	Game.save_game()
	Game.play("win", 1.15)
	burst(pos + Vector3(0, 1.4, 0), 50, Color(Lore.STONES[kind][2]) * 2.0, 6)
	if kind == "life":
		hp = max_hp()
	hud.title(Lore.STONES[kind][0].to_upper(), Lore.STONES[kind][1], 3.4)
	remember()

func watch_stones(dt: float) -> void:
	for q in lodes:
		if not q.n:
			continue
		q.n.rotation.y += dt
		if q.p.distance_to(pos) < 1.7:
			q.n.queue_free()
			q.n = null
			P.stones.append(q.i)
			take_stone(q.kind)
			list_todo()

## A lost power: yours for the rest of the journey.
func take_relic(k: String) -> void:
	if not k in Game.data.relics:
		Game.data.relics.append(k)
	Game.data.relic = k
	relic_cool = 0.0
	Game.save_game()
	Game.play("win")
	Game.play("thunder", 1.4)
	hud.flash = 0.9
	burst(pos + Vector3(0, 1.4, 0), 50, Color(Lore.RELICS[k].color) * 2.0, 8)
	hud.title(Lore.RELICS[k].name.to_upper(), "New power! %s  %s" % ["Tap the round button to use it." if hud.touch else "Press R to use it.", Lore.RELICS[k].text], 6.0)
	show_relic()
	remember()
	aim_goal()

func show_relic() -> void:
	var k: String = Game.data.relic
	hud.relic = {} if k == "" else {"name": Lore.RELICS[k].name, "color": Lore.RELICS[k].color, "tex": hud.icon("r_" + k), "many": Game.data.relics.size() > 1}

func next_relic() -> void:
	var l: Array = Game.data.relics
	if l.size() < 2:
		return
	Game.data.relic = l[(l.find(Game.data.relic) + 1) % l.size()]
	show_relic()
	Game.play("click")
	hud.say("%s: %s" % [Lore.RELICS[Game.data.relic].name, Lore.RELICS[Game.data.relic].text], 3.0)

func open_spot(p: Vector3, from := 0.0) -> Vector3:
	for r in 14:
		for k in 8:
			var a := k * TAU / 8 + r * 0.4
			var q := p + Vector3(cos(a), 0, sin(a)) * (from + r * 1.3)
			var h := hgt(q.x, q.z)
			if h < 0.4 or slope(q.x, q.z).y < 0.9:
				continue
			var c := cell(q)
			if not nav.is_in_boundsv(c) or nav.is_point_solid(c):
				continue
			q.y = h + 0.1
			if push(q, 0.9).distance_to(q) < 0.02 and top(Vector3(q.x, h + 6, q.z)) < h + 1.2:
				q.y = top(Vector3(q.x, h + 1, q.z))
				return q
	return Vector3(p.x, top(Vector3(p.x, hgt(p.x, p.z) + 1, p.z)), p.z)

func place_rides() -> void:
	var kinds: Array = Rides.WHERE.get(id, [])
	if kinds.is_empty():
		return
	var st := Vector3(W0.start[0], 0, W0.start[1])
	var there := st
	for a in W0.town:
		var q := Vector3(a[0], 0, a[1])
		if q.distance_to(st) > there.distance_to(st) and q.distance_to(st) < 170:
			there = q
	var paint := person_mat()
	for i in kinds.size():
		var r: Dictionary = Rides.new().vehicle(kinds[i], paint)
		add_child(r.n)
		if hero.human:
			r.n.scale = Vector3.ONE * 0.80
			r.seat *= 0.80
		var fwd := Vector3(sin(cam_yaw), 0, cos(cam_yaw))
		r.n.position = open_spot(st + fwd * 6 + fwd.cross(Vector3.UP) * 3.5 if i == 0 else there, 0.0 if i == 0 else 3.0)
		r.n.rotation.y = cam_yaw - PI / 2 + 0.9
		rides.append(r)

func get_on(r: Dictionary) -> void:
	riding = r
	mine = r
	ride_t = 0.0
	ride_at = pos
	hero.seat = r.seat
	hero.heading = r.n.rotation.y
	act = ""

func get_off() -> void:
	if riding.is_empty():
		return
	var r := riding
	riding = {}
	hero.seat = 0.0
	hero.rotation.z = 0
	hero.rotation.x = 0
	var side := Vector3(sin(r.n.rotation.y), 0, cos(r.n.rotation.y))
	r.n.position = ride_at
	r.n.rotation = Vector3(-0.12, r.n.rotation.y, 0)
	r.fork.rotation.y = 0.35
	if room == "" and not boss_on:
		var p := push(pos + side * 0.75, 0.4)
		if absf(top(Vector3(p.x, pos.y + 0.6, p.z)) - pos.y) < 0.6:
			pos = p

func ride_logic(use: bool, dt: float) -> void:
	hud.can_ride = rides.size() > 0 and room == "" and not boss_on
	var call_it := tap(KEY_V, "ride")
	if rides.is_empty() or room != "" or boss_on or boss or finishing or swim or posing or act in ["roll", "a1", "a2", "a3", "hurt", "cast"]:
		get_off()
		return
	if busy:
		return
	var key := "Tap Ride" if hud.touch else "Press E"
	if not riding.is_empty():
		ride_t += dt
		ride_at = pos
		if ride_t < 4.0 and hud.hint == "":
			hud.hint = "%s to get off" % key
		if (use and ride_t > 0.4 and hud.hint in ["", "%s to get off" % key]) or call_it:
			hud.hint = ""
			get_off()
			Game.play("click")
		return
	var close := rides.duplicate()
	close.sort_custom(func(a, b): return a.n.position.distance_squared_to(pos) < b.n.position.distance_squared_to(pos))
	for r in close.slice(0, 1):
		if r.n.position.distance_to(pos) < 2.3 and (hud.hint == "" or call_it):
			hud.hint = "%s to ride the %s" % [key, r.name]
			if use or call_it:
				hud.hint = ""
				get_on(r)
				Game.play("chime", 1.5)
				burst(pos + Vector3(0, 0.5, 0), 8, Color(1.6, 1.6, 1.2), 2)
				if not N.get("told_ride", false):
					hud.say("Hold on tight! %s calls your %s to you from anywhere." % ["Tap Ride and it" if hud.touch else "The V key", r.name], 5.0)
				return
	if call_it:
		if mine.is_empty():
			hud.say("Find a %s first. There is one near where you arrived." % rides[0].name, 3.4)
			return
		var q := open_spot(pos, 1.6)
		if q.distance_to(pos) < 12:
			mine.n.position = q
			mine.n.rotation = Vector3(0, atan2(-(pos.z - q.z), pos.x - q.x) + PI / 2, 0)
			Game.play("chime", 1.7)
			burst(q + Vector3(0, 0.6, 0), 24, Color(1.2, 1.8, 2.2), 3)
		else:
			hud.say("There is no room for it here.", 2.4)

## Legs reach for the pedals or the footboard, whatever the body does.
func reach_leg(i: int, dx: float, dy: float) -> void:
	var a: float = hero.L1 if hero.human else 0.391
	var b: float = hero.L2 * 0.93 if hero.human else 0.445
	if hero.human:
		dx *= 0.80
		dy *= 0.80
	var d := clampf(sqrt(dx * dx + dy * dy), 0.2, a + b - 0.01)
	var knee := acos(clampf((d * d - a * a - b * b) / (2 * a * b), -1, 1))
	hero.goal[i] = rad_to_deg(atan2(dx, dy) + atan2(b * sin(knee), a + b * cos(knee)))
	hero.goal[i + 1] = rad_to_deg(knee)

func ride_pose(dt: float, flat: float) -> void:
	var r := riding
	var bike: bool = r.kind == "bike"
	hero.goal = [12.0 if bike else 5.0, -4.0, 34.0, 52.0, 34.0, 52.0, 0.0, 0.0, 0.0, 0.0]
	if bike:
		hero.phase += dt * flat * 0.85
		for q in [[6, 0.0], [8, PI]]:
			var u: float = hero.phase + q[1]
			reach_leg(q[0], 0.06 + 0.13 * cos(-u), 0.86 - 0.31 - 0.13 * sin(-u))
	else:
		reach_leg(6, 0.34, 0.80 - 0.33)
		reach_leg(8, 0.30, 0.80 - 0.33)
	hero.phase = fmod(hero.phase, TAU)
	var f := Vector3(cos(hero.rotation.y), 0, -sin(hero.rotation.y))
	var ya := top(pos + f * 0.5 + Vector3(0, 0.5, 0))
	var yb := top(pos - f * 0.5 + Vector3(0, 0.5, 0))
	var tilt := clampf(atan2(ya - yb, 1.0), -0.5, 0.5) if on_ground else 0.12
	hero.rotation.z = lerpf(hero.rotation.z, tilt, minf(1, dt * 9))
	var turn := clampf(angle_difference(hero.rotation.y, hero.heading), -0.7, 0.7)
	steer_a = lerpf(steer_a, turn, minf(1, dt * 8))
	hero.rotation.x = -steer_a * 0.45 * clampf(flat / 8.0, 0, 1)

## After the traveller has moved, the bike follows underneath.
func ride_follow(dt: float) -> void:
	if riding.is_empty():
		return
	var r := riding
	var flat := Vector2(vel.x, vel.z).length()
	r.n.position = pos
	r.n.rotation = hero.rotation
	r.fork.rotation.y = steer_a * 0.8
	for w in r.wheels:
		w.rotation.z -= dt * flat / r.roll
	if flat > 7 and on_ground and fmod(t, 0.12) < dt:
		burst(pos - Vector3(cos(hero.rotation.y), 0, -sin(hero.rotation.y)) * 0.6 + Vector3(0, 0.1, 0), 1, Color(0.95, 0.95, 1.0) if id == "norway" else Color(0.75, 0.66, 0.5), 1.4)

# ------------------------------------------------------------ charms: a gift for a short time

func has_gift(k: String) -> bool:
	return gifts.get(k, 0.0) > 0

func place_charms() -> void:
	charm_mat = person_mat()
	var used := []
	var names := ["swift", "magnet", "double"]
	var st := Vector3(W0.start[0], 0, W0.start[1])
	var l := []
	for a in W0.coins:
		l.append(Vector3(a[0], 0, a[1]))
	for a in W0.town:
		l.append(Vector3(a[0], 0, a[1]))
	l.sort_custom(func(a, b): return a.distance_squared_to(st) < b.distance_squared_to(st))
	for p in l:
		var near := false
		for q in used:
			if Vector2(q.x - p.x, q.z - p.z).length() < (26.0 if used.size() < 6 else 55.0):
				near = true
				break
		if near or p.distance_to(st) < 12 or used.size() >= 24:
			continue
		var s := open_spot(p, 1.5)
		if s.distance_to(Vector3(p.x, s.y, p.z)) > 9 or road(st, s).size() < 2:
			continue
		used.append(s)
		var k: String = names[(used.size() - 1) % 3]
		var m: Node3D = Rides.new().charm(k, charm_mat)
		add_child(m)
		m.position = s + Vector3(0, 1.15, 0)
		charms.append([m, k, s, 0.0])

func charm_logic(dt: float) -> void:
	for q in charms:
		q[3] = maxf(0, q[3] - dt)
		var d: float = q[2].distance_to(pos)
		q[0].visible = q[3] <= 0 and d < 90 and room == ""
		if not q[0].visible:
			continue
		q[0].rotation.y = t * 1.8
		q[0].position.y = q[2].y + 1.15 + 0.1 * sin(t * 2.2 + q[2].x)
		if d < 1.9 and not busy:
			q[3] = 45.0
			var G: Dictionary = Rides.GIFTS[q[1]]
			gifts[q[1]] = G.time
			Game.play("magic", 1.5)
			burst(q[0].position, 26, Color(G.color) * 1.8, 4)
			hud.say("%s! %s" % [G.name, G.text], 2.6)
	hud.gifts = []
	for k in gifts.keys():
		if not busy:
			var was: float = gifts[k]
			gifts[k] = was - dt
			if was <= 3.05 and ceili(was) != ceili(was - dt) and was > 0.2:
				Game.play("click", 1.5)
		if gifts[k] <= 0:
			gifts.erase(k)
			Game.play("chime", 0.7)
			continue
		var G: Dictionary = Rides.GIFTS[k]
		hud.gifts.append([G.name, gifts[k], G.time, G.color])
	if has_gift("swift") and Vector2(vel.x, vel.z).length() > 5 and fmod(t, 0.06) < dt:
		burst(pos + Vector3(0, randf_range(0.2, 1.2), 0), 1, Color(0.5, 1.6, 2.2), 1.0)

# ------------------------------------------------------------ picture quality

func set_quality() -> void:
	level = int(Game.data.pic) if int(Game.data.pic) >= 0 else maxi(int(Game.data.pic_auto), [0, 3, 3][Game.light])
	if Game.light == 2:      # memory comes before beauty on this device
		level = maxi(level, 3)
	var vp := get_viewport()
	vp.scaling_3d_scale = [1.0, 0.88, 0.76, 0.64, 0.5][level]
	if Game.light == 1 and level == 3:      # the page already draws fewer dots on a phone
		vp.scaling_3d_scale = 0.8
	if Game.light == 2:      # the page draws very few dots already: straight to the screen, no second picture
		vp.scaling_3d_scale = 1.0
	vp.msaa_3d = Viewport.MSAA_2X if level < 2 else Viewport.MSAA_DISABLED
	if solid_mat:
		solid_mat.set_shader_parameter("wet", float(id in ["japan", "london", "florence"]) if level == 0 else 0.0)
	RenderingServer.directional_shadow_atlas_set_size(2048 if level < 2 else (1024 if level < 3 else 256), true)
	sun.shadow_enabled = level < 3
	var near_: float = [92.0, 86.0, 70.0, 56.0, 44.0][level]      # full trees near you, simple ones behind
	for q in tree_nodes:
		if q[1] == "far":
			q[0].visibility_range_begin = near_
		else:
			q[0].visibility_range_end = near_ + (12.0 if q[1] == "low" else 0.0)
	grass_at = Vector3.INF
	paint_t = 0

func _exit_tree() -> void:
	get_viewport().scaling_3d_scale = 1.0

## In Auto the game watches its own speed and lightens the picture until it runs smoothly.
func watch_speed(raw: float) -> void:
	fps_t += raw
	if fps_t < 1.0:
		return
	fps_t = 0.0
	var f := Engine.get_frames_per_second()
	if int(Game.data.pic) >= 0 or level >= 4 or f < 4 or busy or not get_window().has_focus():
		slow_n = 0
		return
	slow_n = slow_n + 1 if f < 50 else 0
	if slow_n >= (2 if f < 34 else 3):
		slow_n = 0
		fps_t = -2.0
		Game.data.pic_auto = mini(4, level + (2 if f < 28 else 1))
		set_quality()

# ------------------------------------------------------------ pause and diary

func pause() -> void:
	if pausing or leaving or hud.asking:
		return
	pausing = true
	remember()
	hud.big_map = false
	while pausing:
		var a: int = await hud.choose("Your journey is saved at this exact spot.", ["Keep playing", "What do I do?", "Open my diary", "Settings", "World map", "Save and go to the title page"], "Paused")
		if a == 0:
			pausing = false
		elif a == 1:
			await open_help()
		elif a == 2:
			await open_diary()
		elif a == 3:
			await settings()
		else:
			remember()
			pausing = false
			leaving = true
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			Game.data.where = "map" if a == 4 else "place"
			Game.save_game()
			Game.go("map" if a == 4 else "menu")
	keys["mouse"] = true

func settings() -> void:
	while true:
		var m := int(Game.data.pic)
		var c := int(Game.data.get("people", 1))
		var z := int(Game.data.get("turn", 1))
		var a: int = await hud.choose("Everything can be changed at any time.", ["Done", "Picture: %s" % (["Automatic", "Best", "Good", "Light", "Fastest"][m + 1]), "People in the streets: %s" % (["Few", "Normal", "Many"][c]), "Camera speed: %s" % (["Slow", "Normal", "Fast"][z]), Game.music_word()], "Settings")
		match a:
			1:
				Game.data.pic = m + 1 if m < 3 else -1
				set_quality()
			2:
				Game.data.people = (c + 1) % 3
			3: Game.data.turn = (z + 1) % 3
			4: Game.switch_music()
			_: return
		Game.save_game()


func side_of(p: Vector3) -> String:
	if Vector2(p.x, p.z).length() < 75:
		return "in the middle of the land"
	return "in the " + way(Vector2(p.x, p.z))

func way(v: Vector2) -> String:
	return ["east", "south-east", "south", "south-west", "west", "north-west", "north", "north-east"][posmod(int(round(v.angle() / (PI / 4))), 8)]

func from_here(p: Vector3) -> String:
	var v := Vector2(p.x - pos.x, p.z - pos.z)
	if v.length() < 25:
		return "right around here"
	return "%s of here, %s" % [way(v), "a short walk" if v.length() < 90 else ("a good walk" if v.length() < 200 else "quite a long way")]

func bed_name() -> String:
	return W0.bed[2] if id != "maldives" else "Hotel Tide, the big white hotel with balconies"

## What a passer-by can tell you: who knows something, in words.
func gossip() -> String:
	if found_count() == 3 and randf() < 0.6:
		return "You look sleepy! Your bed is at %s, %s." % [bed_name(), from_here(Vector3(W0.bed[0], 0, W0.bed[1]))]
	var l := open_guides()
	l.sort_custom(func(a, b): return a.p.distance_to(pos) < b.p.distance_to(pos))
	if l.size() > 0:
		var q: Dictionary = l[0 if l.size() == 1 or randf() < 0.65 else 1]
		if q.g.type == "stone":
			return "There is an old carved stone %s. They say it remembers things." % from_here(q.p)
		return "Looking for something special? Ask %s, %s." % [q.g.who, from_here(q.p)]
	if not P.secret:
		return "Have you heard the story about %s? I never dared to go in." % W0.secret.hint
	if not delve.has("relic") and randf() < 0.5:
		return "Have you been inside %s? They say a lost power sleeps there. And something else, too." % delve.door[4]
	for q in lodes:
		if q.n and randf() < 0.6:
			return "Last night I saw something shine %s, %s." % [q.words, side_of(q.p)]
	return ["What a lovely day for a walk!", "Sleep well tonight. The nights are strange here.", "You have seen more of this place than I have!"].pick_random()

func open_diary() -> void:
	var rows := []
	if not is_night:
		if found_count() == 3:
			rows.append({"pic": hud.icon("i_nightlight"), "head": "Time for bed", "text": "Sleep at %s. It is %s, close to where you first arrived. Stand at the front door and press E." % [bed_name(), from_here(Vector3(W0.bed[0], 0, W0.bed[1]))], "done": false, "known": true})
		if not errand.is_empty():
			rows.append({"pic": hud.icon("i_mapbit"), "head": "Helping %s" % errand.g.who, "text": task_line() + ". It cannot be far.", "done": false, "known": true})
		for f in finds:
			var g: Dictionary = f.guide
			var got := have(f.id)
			var kind := "souvenir" if f.slot < 3 else ("treasure" if f.id == "treasure" else "weapon")
			var clue: String = g.get("text", g.get("done", "")) if g.type in ["stone", "talk"] else g.get("done", "")
			rows.append({"pic": hud.icon("i_gem" if f.id == "treasure" else item_name(f.id)), "head": f.name if got or f.told else "A hidden %s" % kind, "text": f.text if got else (("%s: %s" % [g.who if g.has("who") else "The old stone", clue]) if f.told else "Nobody has told you about this one yet. Talk to people and look for old stones."), "done": got, "known": f.told})
	else:
		for q in trials:
			var text: String = q.get("text", "A guardian stands beside it. Defeat it, then break the seal.")
			if q.kind in ["fires", "collect"] and not q.done:
				var l := []
				for b in q.bits:
					if not b.lit and not side_of(b.p) in l:
						l.append(side_of(b.p))
				text += " %d of %d done. Look %s." % [q.got, q.bits.size(), ", ".join(PackedStringArray(l))] if l.size() > 0 else " You have them all. Bring them together %s." % side_of(q.p)
			elif not q.done:
				text += " It is %s." % side_of(q.p)
			rows.append({"pic": hud.icon({"seal": "i_crystal", "fires": "i_torch", "collect": "i_mapbit", "order": "i_orb"}[q.kind]), "head": q.name, "text": "Done!" if q.done else text, "done": q.done, "known": true})
		rows.append({"pic": hud.icon("i_nightlight"), "head": Lore.BOSS[W0.boss].name.capitalize(), "text": "It waits %s. %s" % [side_of(Vector3(W0.arena[0], 0, W0.arena[1])), "The way is open." if trials_left() == 0 else "The way opens when all 3 trials are done."], "done": false, "known": trials_left() == 0})
	var R0: Dictionary = Lore.RELICS[id]
	rows.append({"pic": hud.icon("r_" + id), "head": R0.name if delve.has("relic") else "A lost power", "text": R0.text if delve.has("relic") else "It sleeps deep inside %s. A guardian watches over it. Without this power nobody can break the heart of %s." % [delve.door[4], Lore.BOSS[W0.boss].name.capitalize()], "done": delve.has("relic"), "known": true})
	for q in lodes:
		var S0: Array = Lore.STONES[q.kind]
		rows.append({"pic": hud.icon("i_crystal"), "head": S0[0] if not q.n else "A hidden stone", "text": S0[1] if not q.n else "The old people say something shines %s, %s." % [q.words, side_of(q.p)], "done": not q.n, "known": true})
	rows.append({"pic": hud.icon("w_" + W0.secret.item), "head": W0.secret.name if have("secret") else "A secret", "text": "The secret weapon of this place." if have("secret") else "People whisper about %s." % W0.secret.hint, "done": have("secret"), "known": false})
	await hud.diary("%s: my diary" % String(W0.name).capitalize(), rows)

func have(i: String) -> bool:
	return i in P.found

func found_count() -> int:
	var k := 0
	for f in finds:
		k += int(f.slot < 3 and have(f.id))
	return k

func aim_goal() -> void:
	list_todo()
	if room == "house":
		hud.goal = "Inside %s" % inside_name
		return
	if room == "hall":
		hud.goal = halls.goal()
	elif room == "delve":
		hud.goal = delve.goal_text()
	elif room != "":
		hud.goal = "%s     Find the hidden weapon" % W0.secret.title if not have("secret") else W0.secret.title
	elif boss_on:
		hud.goal = ""
	elif is_night:
		var left := trials_left()
		hud.goal = "Trials left: %d" % left if left > 0 else "Find the lost power: %s" % delve.door[3] if not delve.has("relic") else "The way is open. Face %s" % Lore.BOSS[W0.boss].name.capitalize()
	elif not errand.is_empty():
		hud.goal = task_line()
	elif not escort.is_empty():
		hud.goal = "Follow %s" % escort.g.who
	elif found_count() < 3:
		hud.goal = "Souvenirs %d / 3     Weapons %d" % [found_count(), weapons_here().size()]
	else:
		hud.goal = "All 3 souvenirs found! Go to bed at %s" % W0.bed[2]

func weapons_here() -> Array:
	var k := []
	for w in Lore.WEAPONS[id]:
		if have(w) or (w == W0.secret.item and have("secret")):
			k.append(w)
	return k

func best_weapon() -> void:
	var k := weapons_here()
	wield(k[-1] if k.size() > 0 else "")

func wield(w: String) -> void:
	weapon = w
	arm = Lore.ARMS.get(w, Lore.ARMS[""])
	hero.hold(kit_mesh.get("w_" + w) if w != "" and fighting() else null)
	hud.weapon = w if fighting() else ""

func next_weapon() -> void:
	var k := weapons_here()
	if k.size() > 1:
		wield(k[(k.find(weapon) + 1) % k.size()])
		Game.play("click")
		hud.say(arm.name, 1.4)

# ------------------------------------------------------------ building the place

func ground_at(x2: float, z2: float) -> Color:
	var s := splat.get_width()
	return splat.get_pixel(clampi(int((x2 + half) / 900.0 * s), 0, s - 1), clampi(int((z2 + half) / 900.0 * s), 0, s - 1))

func make_terrain() -> void:
	var m := ShaderMaterial.new()
	keep(m)
	m.shader = shader("shader_type spatial;\nrender_mode specular_disabled;\n" + COMMON + "
uniform sampler2D splat : filter_linear, repeat_disable; uniform sampler2D sand : source_color, repeat_enable, filter_linear_mipmap_anisotropic; uniform sampler2D grass : source_color, repeat_enable, filter_linear_mipmap_anisotropic; uniform sampler2D rock : source_color, repeat_enable, filter_linear_mipmap_anisotropic; uniform sampler2D pave : source_color, repeat_enable, filter_linear_mipmap_anisotropic; uniform sampler2D waves : repeat_enable, filter_linear_mipmap; uniform vec3 t0:source_color=vec3(1.); uniform vec3 t1:source_color=vec3(1.); uniform vec3 t2:source_color=vec3(1.); uniform vec3 t3:source_color=vec3(1.); uniform float snowy=0.; uniform float wetn=0.; varying vec3 w; varying vec3 nn;
void vertex(){ w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; nn=NORMAL; }
void fragment(){
	vec2 u=w.xz; vec3 mv=texture(waves,u*.0085).rgb; vec3 mz=texture(waves,u*.075).rgb; vec4 s=texture(splat,(u+450.)/900.+(mz.gb-.5)*.0022); float far=smoothstep(35.,150.,length(w-CAMERA_POSITION_WORLD)); vec3 n=normalize(nn);
	float jag=(mz.r-.5)*.42; s.r=smoothstep(.40,.60,s.r+jag); s.g=smoothstep(.36,.62,s.g+jag*.8); s.b=smoothstep(.36,.60,s.b+jag*.7); s.a=smoothstep(.42,.58,s.a+jag*.3);
	vec3 a=mix(vec3(1.),vec3(.86,.89,.95),snowy)*mix(texture(sand,u*.14).rgb,texture(sand,u*.031).rgb,far*.7)*t0; a*=mix(vec3(1.),vec3(.72,.68,.60),smoothstep(.55,-.1,w.y)*(1.-snowy)); a=mix(a,a*vec3(.80,.88,1.),snowy*smoothstep(.35,.75,mv.r)*.7);
	vec3 gr=mix(texture(grass,u*.19).rgb,texture(grass,u*.043+.3).rgb,.25+far*.55)*t1; gr*=mix(mix(vec3(.78,.82,.80),vec3(.98,.92,.80),smoothstep(.30,.70,mv.r)),vec3(1.),snowy); a=mix(a,gr,s.r);
	if(s.g>.01){ vec3 an=abs(n); an=an*an; an/=an.x+an.y+an.z; vec3 ro=texture(rock,w.zy*vec2(.085,.085)).rgb*an.x+texture(rock,u*.085).rgb*an.y+texture(rock,w.xy*.085).rgb*an.z; ro=mix(ro,texture(rock,w.xy*.023+w.z*.013).rgb,.25+far*.35)*t2; ro*=.82+.30*n.y; a=mix(a,ro,s.g); }
	if(s.b>.01) a=mix(a,mix(texture(sand,u*.17).rgb*vec3(.86,.70,.52),texture(sand,u*.21).rgb*vec3(.62,.70,.88),snowy),s.b);
	if(s.a<.99) a=mix(texture(pave,u*.27).rgb*t3,a,s.a);
	a*=mix(.93,1.06,mv.g); AO=.70+.30*n.y; ALBEDO=a; ROUGHNESS=1.; vec3 L=lampglow(w,n); EMISSION=a*L;
	if(wetn>0. && s.a<.6){ float pu=smoothstep(.60,.66,mv.b*.5+mz.r*.5)*wetn; ALBEDO=mix(a,a*vec3(.42,.46,.58),pu*.6); EMISSION+=lampglow(w+vec3(0.,0.,-1.2),vec3(0.,1.,0.))*(.10+pu*.55)*wetn*night+pu*night*vec3(.05,.08,.15); }
}" + LIGHT)
	m.set_shader_parameter("splat", load(W + id + "/splat.png"))
	m.set_shader_parameter("waves", tex("waves"))
	var keys2 := ["sand", "grass", "rock", "pave"]
	for i in 4:
		m.set_shader_parameter(keys2[i], tex(W0.ground[i]))
		m.set_shader_parameter("t%d" % i, Color(W0.tint[i]) if W0.has("tint") else Color.WHITE)
	m.set_shader_parameter("snowy", float(W0.ground[0] == "snow"))
	m.set_shader_parameter("wetn", float(id in ["japan", "london", "florence", "baghdad"]) * (1.0 if id in ["japan", "london"] else 0.35))
	var cells := 50
	var chunks := int((n - 1) / cells)
	const LODS := [[1, 0.0, 105.0], [2, 105.0, 215.0], [5, 215.0, 0.0]]
	for q3 in LODS:
		var lod: int = q3[0]
		for cj in chunks:
			for ci in chunks:
				var v := PackedVector3Array()
				var nm := PackedVector3Array()
				var ix := PackedInt32Array()
				var c: int = cells / lod
				var highest := -99.0
				var drop := 0.0 if lod == 1 else (0.10 if lod == 2 else 0.35)
				var o := Vector3((ci + 0.5) * cells * step - half, 0, (cj + 0.5) * cells * step - half)
				for j in c + 1:
					for i in c + 1:
						var gi: int = ci * cells + i * lod
						var gj: int = cj * cells + j * lod
						var h := hmap[gj * n + gi]
						highest = maxf(highest, h)
						v.append(Vector3(gi * step - half, h - drop, gj * step - half) - o)
						var a0 := hmap[gj * n + maxi(gi - 1, 0)]
						var a1 := hmap[gj * n + mini(gi + 1, n - 1)]
						var b0 := hmap[maxi(gj - 1, 0) * n + gi]
						var b1 := hmap[mini(gj + 1, n - 1) * n + gi]
						nm.append(Vector3(a0 - a1, 2 * step, b0 - b1).normalized())
						if i < c and j < c:
							var q: int = j * (c + 1) + i
							ix.append_array([q, q + 1, q + c + 1, q + 1, q + c + 2, q + c + 1])
				if highest < -7:
					continue
				var arr := []
				arr.resize(Mesh.ARRAY_MAX)
				arr[Mesh.ARRAY_VERTEX] = v
				arr[Mesh.ARRAY_NORMAL] = nm
				arr[Mesh.ARRAY_INDEX] = ix
				var me := ArrayMesh.new()
				me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
				var mi := MeshInstance3D.new()
				mi.mesh = me
				mi.position = o
				mi.material_override = m
				mi.visibility_range_begin = q3[1]
				mi.visibility_range_end = q3[2]
				mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				add_child(mi)

const WATER := {"norway": ["5cc4d8", "2a86b4", "174a7e"], "brazil": ["5cc09a", "2a8f86", "14585e"], "egypt": ["6fd0b8", "2c9cac", "15607e"], "baghdad": ["5cc4b8", "2a8fa4", "17567a"], "florence": ["6cbca8", "3a8f9c", "1c5674"], "mexico": ["5fe6d4", "1fbcbc", "0d7690"], "japan": ["66c8c4", "2c8fac", "175a86"], "london": ["5c9ca0", "33748a", "1b4866"]}
func big_sea() -> void:
	sea = ShaderMaterial.new()
	keep(sea)
	var hi := Image.create_from_data(n, n, false, Image.FORMAT_RF, hmap.to_byte_array())
	sea.shader = shader(SEA_CODE)
	sea.set_shader_parameter("bed", ImageTexture.create_from_image(hi))
	sea.set_shader_parameter("waves", tex("waves"))
	sea.set_shader_parameter("cau", tex("caustic"))
	sea.set_shader_parameter("reefs", 1.0 if id in ["maldives", "mexico", "home"] else 0.35)
	if look.has("magic"):
		sea.set_shader_parameter("magic", Color(look.magic))
	var c: Array = WATER.get(id, ["35d6cf", "12a3c4", "0a63a6"])
	for i in 3:
		sea.set_shader_parameter("w%d" % i, Color(c[i]))
	for q in [[260.0, 56, 0.0], [5200.0, 30, -0.12]]:
		var m := MeshInstance3D.new()
		var p := PlaneMesh.new()
		p.size = Vector2(q[0], q[0])
		p.subdivide_width = q[1]
		p.subdivide_depth = q[1]
		m.mesh = p
		m.material_override = sea
		m.position.y = q[2]
		m.extra_cull_margin = 50
		add_child(m)
		boats.append(m)

const SEA_CODE := "shader_type spatial;\nrender_mode unshaded, shadows_disabled;\n" + COMMON + "
uniform sampler2D bed : filter_linear, repeat_disable; uniform sampler2D waves : filter_linear_mipmap, repeat_enable; uniform sampler2D cau : filter_linear_mipmap, repeat_enable; uniform vec3 hor : source_color; uniform vec3 top : source_color; uniform vec3 glowc : source_color; uniform float dusk=0.; uniform vec3 w0:source_color; uniform vec3 w1:source_color; uniform vec3 w2:source_color; uniform vec3 orb=vec3(0.,1.,0.); uniform vec3 shock=vec3(0.,0.,-1.); uniform vec3 magic:source_color=vec3(.1,.9,.9); uniform float reefs=1.; varying vec3 w;
void vertex(){ w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; float k=smoothstep(220.,20.,length(w-CAMERA_POSITION_WORLD)); VERTEX.y+=(sin(w.x*.35+TIME*1.1)+sin(w.z*.42-TIME*1.3+w.x*.12))*.07*k; }
void fragment(){
	vec2 bu=(w.xz+450.)/900.; float ins=step(0.,min(min(bu.x,bu.y),min(1.-bu.x,1.-bu.y))); float b=mix(-16.,texture(bed,bu).r,ins); float d=max(-b,0.); vec3 V=normalize(CAMERA_POSITION_WORLD-w); float dist=length(w-CAMERA_POSITION_WORLD); float T=TIME;
	vec3 n1=texture(waves,w.xz*.045+vec2(T*.012,T*.007)).rgb*2.-1.; vec3 n2=texture(waves,w.xz*.013-vec2(T*.004,-T*.005)).rgb*2.-1.; vec2 nx=(n1.xy*.65+n2.xy*.8)*mix(.22,.06,smoothstep(20.,300.,dist)); vec3 N=normalize(vec3(nx.x,1.,nx.y)); vec3 R=reflect(-V,N); R.y=abs(R.y);
	vec2 cu=w.xz*.115+nx*.35; vec3 k1=texture(cau,cu+vec2(T*.010,T*.006)).rgb; vec3 k2=texture(cau,cu*.63+vec2(-T*.008,T*.009)+.4).rgb; float web=k1.r*k2.r*1.4+max(k1.r,k2.r)*.30;
	vec3 clear=mix(vec3(.93,.90,.74),w0,smoothstep(-.05,1.1,d)); vec3 deep=mix(clear,w1,smoothstep(1.2,5.5,d)); deep=mix(deep,w2,smoothstep(5.,14.,d));
	float rf=texture(cau,w.xz*.021+nx*.10).g*smoothstep(.9,2.2,d)*smoothstep(8.5,4.,d)*reefs; deep=mix(deep,mix(deep*vec3(.38,.62,.66),deep*vec3(.62,.70,.60),k1.g),rf*.62);
	deep=mix(deep,deep*vec3(.80,.58,.66)+glowc*.05,dusk); vec3 ng=mix(w0*vec3(.05,.30,.42),mix(vec3(.010,.085,.20),w2*.35,.4),smoothstep(.2,5.,d)); deep=mix(deep,ng,night);
	deep+=web*smoothstep(6.5,.5,d)*mix(vec3(.34,.42,.34),vec3(.0),night);
	float F=.02+.98*pow(1.-max(dot(N,V),0.),5.); vec3 re=mix(hor,top,1.-exp(-R.y*3.)); vec3 c=mix(deep,re,clamp(F*.85,0.,.80));
	float sp=max(dot(R,orb),0.); c+=(pow(sp,mix(260.,110.,night))*1.6+pow(sp,16.)*.16)*mix(glowc,vec3(.70,.92,1.25),night)*smoothstep(0.,.08,orb.y); c+=step(.985,k1.b*k2.b)*0.;
	float sw=n2.z*.5+.5; float ed=d+.55*(k1.b-.5)*.5+.35*n1.x; float t1=.18+.20*sin(T*.7+n2.x*7.); float fo=smoothstep(t1+.16,t1-.02,ed); float l2=.75+.35*sin(T*.7+n2.x*7.+1.5); fo+=smoothstep(.13,.02,abs(ed-l2))*.85; float l3=1.6+.5*sin(T*.55+n2.y*8.); fo+=smoothstep(.10,.01,abs(ed-l3))*.55*k2.b; fo=clamp(fo*(.55+.6*k1.b),0.,1.)*ins; c=mix(c,mix(vec3(1.),vec3(.52,.86,.98),night),fo*.92);
	float cap=smoothstep(.80,.92,k1.b*.45+texture(waves,w.xz*.021+vec2(T*.02,0.)).b*.62)*smoothstep(3.,8.,d)*smoothstep(260.,40.,dist); c=mix(c,mix(vec3(1.),vec3(.25,.55,.80),night),cap*.32);
	float gl=smoothstep(.6,1.,night)*(.45+midnight*.6)*smoothstep(260.,20.,dist)*smoothstep(9.,.2,d); c+=(web*.85+fo*.35+.16)*magic*gl;
	if(shock.z>=0.){ float ss=abs(length(w.xz-shock.xy)-shock.z); c+=vec3(.3,1.,1.2)*exp(-ss*.8)*exp(-shock.z*.03); }
	c+=lampglow(w,vec3(0.,1.,0.))*.12; ALBEDO=mix(c,hor*mix(1.,.85,night),smoothstep(500.,2400.,dist)*.85);
}"

# ------------------------------------------------------------ the painted world: few big pieces, so it runs fast

var solid_mat: ShaderMaterial      # every wall, roof, stone and plank in the place
var leaf_mat: ShaderMaterial       # every leaf, blade and flower
var tex_list := []
var ao_list := []
var leaf_list := []
var glow_c := PackedColorArray()
var glow_p := PackedFloat32Array()

const SOLID_CODE := "shader_type spatial;\nrender_mode specular_disabled;\n" + COMMON + "
uniform sampler2DArray texs : source_color, repeat_enable, filter_linear_mipmap_anisotropic; uniform sampler2DArray inks : repeat_disable, filter_linear_mipmap_anisotropic; uniform vec4 glowc[48]; uniform float glowp[48]; uniform float tod = 0.; uniform float wet = 0.; varying vec3 w; varying vec3 nw; varying flat vec2 lay; varying flat float gi; varying vec2 au;
void vertex(){ w = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; nw = NORMAL; lay = floor(UV2); au = (UV2-lay)*1.002; gi = floor(COLOR.a*255.+.5); }
void fragment(){
	vec3 a = texture(texs, vec3(UV, lay.x)).rgb * pow(COLOR.rgb, vec3(1.0)); vec3 n = normalize(nw);
	if(lay.y > .5){ float o = texture(inks, vec3(au, lay.y-1.)).r; a *= mix(vec3(.46,.44,.60), vec3(1.), smoothstep(.28,.92,o)); a = mix(vec3(.085,.040,.028), a, smoothstep(.07,.26,o)); }
	int g = int(gi); vec3 em = vec3(0.);
	if(g > 0){ vec4 q = glowc[g]; float r = fract(sin(dot(floor(w/vec3(5.,3.1,5.)), vec3(12.9,45.1,78.2)))*43758.5); float on = q.a < 0. ? 1. : smoothstep(q.a+r*.06, q.a+r*.06+.015, tod); if(q.a > .5 && r > .86) on *= .15; a = q.a < 0. ? a : mix(a*vec3(.66,.80,.98), a, on); em = (a*.85+.16)*q.rgb*on*glowp[g]*.62; }
	ALBEDO = a; ROUGHNESS = 1.; AO = .72+.28*n.y;
	vec3 L = lampglow(w, n); EMISSION = a*L + em;
	if(wet > 0. && n.y > .7) EMISSION += lampglow(w+vec3(0.,0.,-1.1), vec3(0.,1.,0.))*wet*.10*a.r;
}" + LIGHT

const LEAF_CODE := "shader_type spatial;\nrender_mode specular_disabled, cull_disabled;\n" + COMMON + "
uniform sampler2DArray texs : source_color, filter_linear_mipmap, repeat_disable; varying vec3 w; varying flat float lay; varying float sh; varying vec3 nw;
void vertex(){ nw = normalize((MODEL_MATRIX*vec4(NORMAL,0.)).xyz); lay = floor(UV2.x+INSTANCE_CUSTOM.x+.5); vec3 q = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; float k = COLOR.g*2.5; VERTEX.x += (sin(TIME*1.4+q.x*.35+q.z*.2)*.05+sin(TIME*3.1+q.x*2.3+q.z)*.015)*k; VERTEX.y += sin(TIME*1.9+q.x*1.3)*.016*k; w = q; sh = COLOR.r; }
void fragment(){
	vec4 c = texture(texs, vec3(UV, lay)); vec2 dx = dFdx(UV)*512.; float mip = max(0., .5*log2(max(dot(dx,dx), .0001))); float face = abs(dot(normalize(cross(dFdx(VERTEX),dFdy(VERTEX))),VIEW)); if(c.a*(1.+mip*.30)*smoothstep(.10,.34,face) < .42) discard;
	NORMAL = normalize((VIEW_MATRIX*vec4(nw,0.)).xyz); vec3 a = c.rgb*mix(vec3(.42,.54,.68), vec3(1.10,1.08,1.0), sh); ALBEDO = a; ROUGHNESS = 1.; EMISSION = a*lampglow(w, vec3(0.,1.,0.))*.75 + a*vec3(.02,.35,.42)*midnight*.5;
}
void light(){ float nl = dot(NORMAL,LIGHT); DIFFUSE_LIGHT += (.40+.60*smoothstep(-.5,.7,nl))*mix(.22,1.,ATTENUATION)*LIGHT_COLOR*.3183; }"

func layer(list: Array, n2: String) -> int:
	var i := list.find(n2)
	if i < 0:
		list.append(n2)
		i = list.size() - 1
	return i

func stack(list: Array, size: int, fmt: Image.Format, plain: Color) -> Texture2DArray:
	var ims: Array[Image] = []
	for q in list:
		var im: Image = null
		var t2 := tex(q) if q != "" else null
		if t2:
			im = t2.get_image()
			if im.is_compressed():
				im.decompress()
			im = im.duplicate()
			if im.has_mipmaps():
				im.clear_mipmaps()
			if im.get_format() != fmt:
				im.convert(fmt)
			if im.get_width() != size or im.get_height() != size:
				im.resize(size, size, Image.INTERPOLATE_BILINEAR)
		else:
			im = Image.create(size, size, false, fmt)
			im.fill(plain)
		im.generate_mipmaps()
		ims.append(im)
	var a := Texture2DArray.new()
	a.create_from_images(ims)
	return a

## Bakes texture number, colour, shade map and glow into a prefab, leaving one single surface.
func flatten(m: Mesh, nm: String, ao_on: bool, book: Dictionary) -> ArrayMesh:
	var st := SurfaceTool.new()
	var got := false
	var ao := layer(ao_list, "ao_" + nm.to_lower()) + 1 if ao_on else 0
	for i in m.get_surface_count():
		var mn: String = m.surface_get_material(i).resource_name
		if mn == "falls":
			continue
		if nm == "houseA" and mn == "sign_hotel":
			mn = "sign_door"      # only the real hotel says Hotel Tide
		var g := 0
		var l: Array
		if book.glow.has(mn):
			l = book.glow[mn]
			g = book.glow.keys().find(mn) + 1
		else:
			l = book.plain.get(mn, [mn, "ffffff"])
		var A := m.surface_get_arrays(i)
		var k: int = A[Mesh.ARRAY_VERTEX].size()
		var c := Color(l[1])
		c.a = g / 255.0
		var cs := PackedColorArray()
		cs.resize(k)
		cs.fill(c)
		A[Mesh.ARRAY_COLOR] = cs
		var lay := float(layer(tex_list, l[0]))
		var u2 := PackedVector2Array()
		u2.resize(k)
		if ao > 0 and A[Mesh.ARRAY_TEX_UV2] != null:
			var u: PackedVector2Array = A[Mesh.ARRAY_TEX_UV2]
			for j in k:
				u2[j] = Vector2(lay + clampf(u[j].x, 0, 1) * 0.997, ao + clampf(u[j].y, 0, 1) * 0.997)
		else:
			u2.fill(Vector2(lay + 0.3, 0.3))
		A[Mesh.ARRAY_TEX_UV2] = u2
		A[Mesh.ARRAY_TANGENT] = null
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
		st.append_from(am, 0, Transform3D())
		got = true
	return st.commit() if got else null

## Shares corner points between triangles: smaller, and safe to join with other pieces.
func indexed(A: Array) -> ArrayMesh:
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
	var st := SurfaceTool.new()
	st.create_from(am, 0)
	st.index()
	return st.commit()

func leafy_mesh(m: ArrayMesh, k: String) -> ArrayMesh:
	var A := m.surface_get_arrays(0)
	var u2 := PackedVector2Array()
	u2.resize(A[Mesh.ARRAY_VERTEX].size())
	u2.fill(Vector2(layer(leaf_list, k), 0))
	A[Mesh.ARRAY_TEX_UV2] = u2
	A[Mesh.ARRAY_TANGENT] = null
	return indexed(A)

var piles := {}                    # "kind|i|j" -> SurfaceTool
func pile(kind: String, m: Mesh, xf: Transform3D, size: float) -> void:
	var key := "%s|%d|%d" % [kind, int(floor(xf.origin.x / size)), int(floor(xf.origin.z / size))]
	if not piles.has(key):
		piles[key] = [SurfaceTool.new(), Vector3.ZERO, 0]
	piles[key][0].append_from(m, 0, xf)

func lay_piles() -> void:
	solid_mat = ShaderMaterial.new()
	solid_mat.shader = shader(SOLID_CODE)
	keep(solid_mat)
	leaf_mat = ShaderMaterial.new()
	leaf_mat.shader = shader(LEAF_CODE)
	keep(leaf_mat)
	solid_mat.set_shader_parameter("texs", stack(tex_list, [512, 256, 128][Game.light], Image.FORMAT_RGB8, Color.WHITE))
	if ao_list.size() > 0:
		solid_mat.set_shader_parameter("inks", stack(ao_list, [1024, 512, 256][Game.light], Image.FORMAT_R8, Color.WHITE))
	if leaf_list.size() > 0:
		leaf_mat.set_shader_parameter("texs", stack(leaf_list, [512, 256, 256][Game.light], Image.FORMAT_RGBA8, Color.WHITE))
	solid_mat.set_shader_parameter("glowc", glow_c)
	solid_mat.set_shader_parameter("glowp", glow_p)
	solid_mat.set_shader_parameter("wet", float(id in ["japan", "london", "florence"]))
	for key in piles:
		var k: String = key.split("|")[0]
		var m := MeshInstance3D.new()
		var me: ArrayMesh = piles[key][0].commit(null, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES if not k in ["near", "trunk", "far", "low"] else 0)
		m.mesh = me
		m.name = "%s_%d" % [k, get_child_count()]
		m.material_override = leaf_mat if k in ["leaf", "near", "far", "low"] else solid_mat
		# distances count from the middle of the pile
		var mid := me.get_aabb().get_center()
		match k:
			"near", "trunk":
				m.visibility_range_end = NEAR_TREES
			"far":
				m.visibility_range_begin = NEAR_TREES
				m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			"low":
				m.visibility_range_end = NEAR_TREES + 12
				m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if k in ["near", "trunk", "far", "low"]:
			var p: PackedStringArray = key.split("|")
			mid = Vector3((float(p[1]) + 0.5) * PLOT, mid.y, (float(p[2]) + 0.5) * PLOT)
			m.position = mid
			var st := SurfaceTool.new()
			st.append_from(me, 0, Transform3D(Basis(), -mid))
			m.mesh = st.commit(null, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
			tree_nodes.append([m, k])
		add_child(m)
	piles.clear()

const NEAR_TREES := 92.0
var tree_nodes := []
const PLOT := 64.0

func load_kits() -> void:
	var plain := ImageTexture.create_from_image(Image.create_from_data(1, 1, false, Image.FORMAT_RGB8, PackedByteArray([255, 255, 255])))
	var book: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(W + "kit_mats.json"))
	const OWN := ["portal", "rune", "glowteal", "glowcoral", "glowviolet", "glowice", "glowgreen", "glowgold", "glowdream", "glowgem", "glowpool", "glowshroom", "glowjar", "glowlanternr", "fire", "glowlantern", "lampglass"]
	glow_c.resize(48)
	glow_p.resize(48)
	var gi := 1
	for mn in book.glow:
		var g: Array = book.glow[mn]
		var warm := Color(g[1]) if mn in OWN else Color(1, 0.80, 0.48)
		warm = warm.srgb_to_linear()
		var at := -1.0 if g[3] == "a" else 0.50
		if mn in ["portal", "rune"]:
			at = 0.75
		glow_c[gi] = Color(warm.r, warm.g, warm.b, at)
		glow_p[gi] = g[2] * 1.5
		gi += 1
	var by := {}
	for f in W0.kits + ["kit_items", "kit_deco"]:
		if not FileAccess.file_exists(W + f + ".json"):
			continue
		var K: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(W + f + ".json"))
		for k in K:
			kit[k] = K[k]
	for p in W0.place + W0.get("deco", []):
		if not kit.has(p[0]):
			continue
		if not by.has(p[0]):
			by[p[0]] = []
		var b := Basis(Vector3.UP, p[4]).scaled(Vector3.ONE * p[5])
		if p[0] == "bridge":
			b = Basis(Vector3.UP, p[4]) * Basis(Vector3(0, 0, 1), p[7]) * Basis.from_scale(Vector3(p[6] * 1.01, 1, 1))
		by[p[0]].append(Transform3D(b, Vector3(p[1], p[2], p[3])))
		solidify(p[0], Vector3(p[1], p[2], p[3]), p[4], p[5])
	var R: Dictionary = Lore.ROOMS[id]
	for q in [[W0.secret.room, 0, 0, 0, 1]] + R.props:
		if not by.has(q[0]):
			by[q[0]] = []
		var at := ROOM + Vector3(q[1], 0, q[2])
		by[q[0]].append(Transform3D(Basis(Vector3.UP, q[3]).scaled(Vector3.ONE * q[4]), at))
		solidify(q[0], at, q[3], q[4])
	kit_mesh = {}
	for f in W0.kits + ["kit_items", "kit_deco"]:
		if not ResourceLoader.exists(W + f + ".glb"):
			continue
		var scene: Node = load(W + f + ".glb").instantiate()
		for m in scene.find_children("*", "MeshInstance3D", true, false):
			var nm := String(m.name)
			var moving: bool = f == "kit_items"
			var stone: bool = nm in ["rock0", "rock1", "rock2"]
			if not by.has(nm) and not moving and not f == "kit_common" and not stone and not nm in ["helico", "seal", "gear", "flycarpet"] and not nm in KEEP:
				continue
			var ao_on: bool = kit.get(nm, {}).get("ao", 0) > 0 and tex("ao_" + nm.to_lower()) != null
			if nm in ["gear", "flycarpet"]:
				if (nm == "gear") == (id == "london") and id in ["london", "baghdad"]:
					alive[nm] = flatten(m.mesh, nm, ao_on, book)
				continue
			if by.has(nm) or stone or nm in KEEP:
				var one := flatten(m.mesh, nm, ao_on, book)
				if nm in KEEP:
					flat[nm] = one
				if stone:
					stones[nm] = one
				if one and by.has(nm):
					for x3 in by[nm]:
						pile("kit", one, x3, 130.0)
				var sets := {}
				for l in kit[nm].leaf:
					if not sets.has(l[4]):
						sets[l[4]] = []
					sets[l[4]].append(l)
				for k in (sets if by.has(nm) else {}):
					var lm := leafy_mesh(leaf_mesh(sets[k], rng), k)
					for x3 in by.get(nm, []):
						pile("leaf", lm, x3, 130.0)
			var water := -1
			for i in m.mesh.get_surface_count():
				var mn: String = m.mesh.surface_get_material(i).resource_name
				if not moving and mn != "falls" and not f == "kit_common":
					continue
				var q := ShaderMaterial.new()
				keep(q)
				if mn == "falls":
					q.shader = shader("shader_type spatial;\nrender_mode unshaded, cull_disabled;\nuniform float night=0.; uniform float midnight=0.; uniform sampler2D lamps; uniform sampler2D cau : repeat_enable, filter_linear_mipmap;\nvoid fragment(){ float a=texture(cau,vec2(UV.x*1.3,UV.y*.35-TIME*.42)).r*.6+texture(cau,vec2(UV.x*2.9,UV.y*.6-TIME*.66)).r*.4; float foam=smoothstep(.30,.75,a)+smoothstep(.8,.0,UV.y)*.6; vec3 c=mix(vec3(.30,.74,.90),vec3(1.),clamp(foam,0.,1.)); ALBEDO=c*mix(vec3(1.),vec3(.26,.46,.80),night); }")
					q.set_shader_parameter("cau", tex("caustic"))
					water = i
				elif book.glow.has(mn):
					var g: Array = book.glow[mn]
					q.shader = glow_shader
					q.set_shader_parameter("tex", tex(g[0]) if g[0] != "" else plain)
					q.set_shader_parameter("tint", Color(g[1]))
					if mn in OWN:
						q.set_shader_parameter("warm", Color(g[1]))
					if g[3] == "a":
						q.set_shader_parameter("on", g[2])
						if mn in ["portal", "rune"]:
							glows.append([q, 0.75, g[2] * 1.4])
					else:
						glows.append([q, 0.50 + 0.07 * rng.randf(), g[2]])
				else:
					q.shader = paint_shader
					var l: Array = book.plain.get(mn, [mn, "ffffff"])
					q.set_shader_parameter("tex", tex(l[0]) if l[0] != "" else plain)
					q.set_shader_parameter("tint", Color(l[1]))
					if ao_on:
						q.set_shader_parameter("ao", tex("ao_" + nm.to_lower()))
						q.set_shader_parameter("useao", 1.0)
					if moving:
						q.set_shader_parameter("lit", 0.12)
				m.mesh.surface_set_material(i, q)
			kit_mesh[nm] = m.mesh
			if water >= 0 and by.has(nm):
				var fm := ArrayMesh.new()
				fm.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, m.mesh.surface_get_arrays(water))
				fm.surface_set_material(0, m.mesh.surface_get_material(water))
				many(fm, by[nm], null, 0.0, false)
		scene.free()
	for d in W0.decks:
		var a := Vector2(d[0], d[1])
		var b := Vector2(d[2], d[3])
		var dir := (b - a).normalized()
		decks.append({"a": a, "dir": dir, "side": Vector2(-dir.y, dir.x), "len": a.distance_to(b), "y0": d[4], "y1": d[5], "arch": d[6], "w": 1.75})
	kit_book = book

var kit_book := {}
var stones := {}

## Walls to bump into, floors to stand on, lamps to light: all from the prefab's own notes.
func solidify(k: String, at: Vector3, yaw: float, s: float) -> void:
	var K: Dictionary = kit[k]
	var t3 := Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * s), at)
	for q in K.solid:
		var c := t3 * Vector3(q[1], 0, q[2])
		if q[0] == "box":
			add_solid("box", c.x, c.z, q[3] * s, q[4] * s, yaw, at.y - 3, at.y + q[5] * s)
		else:
			add_solid("cyl", c.x, c.z, q[3] * s, 0, 0, at.y - 3, at.y + q[4] * s)
	for q in K.get("plat", []):
		var c := t3 * Vector3(q[0], 0, q[1])
		var e := [Vector2(c.x, c.z), q[2] * s, q[3] * s, yaw, at.y + q[4] * s, at.y + q[5] * s, q.size() > 6]
		var r := maxf(e[1], e[2]) * 1.45 + 1.0
		for i in range(int(floor((c.x - r) / 12)), int(floor((c.x + r) / 12)) + 1):
			for j in range(int(floor((c.z - r) / 12)), int(floor((c.z + r) / 12)) + 1):
				var key := Vector2i(i, j)
				if not plats.has(key):
					plats[key] = []
				plats[key].append(e)
	for l in K.lamps:
		var kind: String = l[3]
		if kind == "farwin":
			continue
		var on := float(l[4])
		lamps.append({"p": t3 * Vector3(l[0], l[1], l[2]), "c": {"lantern": Color(1.0, 0.66, 0.28), "window": Color(1.0, 0.68, 0.34), "upwin": Color(1.0, 0.68, 0.36), "beacon": Color(1, 0.86, 0.6), "room": Color(1, 0.76, 0.46), "fire": Color(1.0, 0.55, 0.2), "cold": Color(0.35, 0.8, 1.0), "violet": Color(0.75, 0.4, 1.0)}[kind],
			"r": {"lantern": 9.5, "window": 6.0, "upwin": 4.5, "beacon": 14.0, "room": 6.5, "fire": 11.0, "cold": 10.0, "violet": 11.0}[kind] * maxf(1.0, s), "k": {"lantern": 1.7, "window": 1.1, "upwin": 0.7, "beacon": 1.6, "room": 1.5, "fire": 1.8, "cold": 1.3, "violet": 1.4}[kind], "on": on if on < 0 else on + randf() * 0.05, "s": randf() * 9})

## Highest thing to stand on at a point: land, bridges, floors, steps.
func top(p: Vector3) -> float:
	var h := hgt(p.x, p.z) if p.x < 1000 else -50.0
	for d in decks:
		var a: Vector2 = d.a
		var q := Vector2(p.x, p.z) - a
		var u: float = q.dot(d.dir)
		if u > -1.6 and u < d.len + 1.6 and absf(q.dot(d.side)) < d.w:
			var k := clampf(u / d.len, 0, 1)
			var y: float = lerpf(d.y0, d.y1, k) + d.arch * sin(PI * k)
			if p.y > y - 1.3:
				h = maxf(h, y)
	for e in plats.get(Vector2i(int(floor(p.x / 12)), int(floor(p.z / 12))), []):
		var l := (Vector2(p.x, p.z) - (e[0] as Vector2)).rotated(e[3])
		if absf(l.x) < e[1] and absf(l.y) < e[2] and (e.size() < 7 or not e[6] or l.length() < e[1]):
			var y: float = e[4] if e[4] == e[5] else lerpf(e[5], e[4], (l.y / e[2]) * 0.5 + 0.5)
			if p.y > y - 1.15:
				h = maxf(h, y)
	return h

## True where a floor or a deck would cut through the body: too high to step on, too low to walk under.
func slab(p: Vector3) -> bool:
	for e in plats.get(Vector2i(int(floor(p.x / 12)), int(floor(p.z / 12))), []):
		var l := (Vector2(p.x, p.z) - (e[0] as Vector2)).rotated(e[3])
		if absf(l.x) < e[1] and absf(l.y) < e[2] and (e.size() < 7 or not e[6] or l.length() < e[1]):
			var y: float = e[4] if e[4] == e[5] else lerpf(e[5], e[4], (l.y / e[2]) * 0.5 + 0.5)
			if y - p.y >= 1.15 and y - p.y < 1.8:
				return true
	for d in decks:
		var q := Vector2(p.x, p.z) - (d.a as Vector2)
		var u: float = q.dot(d.dir)
		if u > 0 and u < d.len and absf(q.dot(d.side)) < d.w:
			var y: float = lerpf(d.y0, d.y1, u / d.len) + d.arch * sin(PI * u / d.len)
			if y - p.y >= 1.3 and y - p.y < 1.8:
				return true
	return false

func make_nav() -> void:
	var g := FileAccess.get_file_as_bytes(W + id + "/nav.bin")
	nav.region = Rect2i(0, 0, 450, 450)
	nav.cell_size = Vector2(2, 2)
	nav.offset = Vector2(-half + 1, -half + 1)
	nav.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	nav.update()
	for j in 450:
		for i in 450:
			var v := g[j * 450 + i]
			if v == 1:
				nav.set_point_solid(Vector2i(i, j))
			elif v == 2:
				nav.set_point_weight_scale(Vector2i(i, j), 3.0)
			elif v == 0:
				nav.set_point_weight_scale(Vector2i(i, j), 1.5)

func nav_cell(p: Vector3) -> Vector2i:
	return Vector2i(clampi(int((p.x + half) / 2), 0, 449), clampi(int((p.z + half) / 2), 0, 449))

func cell(p: Vector3) -> Vector2i:
	var c := Vector2i(clampi(int((p.x + half) / 2), 0, 449), clampi(int((p.z + half) / 2), 0, 449))
	if not nav.is_point_solid(c):
		return c
	for r in range(1, 6):
		var best := Vector2i(-1, -1)
		var bd := 1e9
		for j in range(-r, r + 1):
			for i in range(-r, r + 1):
				var q := c + Vector2i(i, j)
				if nav.is_in_boundsv(q) and not nav.is_point_solid(q):
					var dd := (nav.get_point_position(q) - Vector2(p.x, p.z)).length_squared()
					if dd < bd:
						bd = dd
						best = q
		if best.x >= 0:
			return best
	return c

func road(a: Vector3, b: Vector3) -> PackedVector2Array:
	return nav.get_point_path(cell(a), cell(b), true)

## One tree or bush of every kind: [trunk, trunk picture, leaves, leaf picture]
func species(r: RandomNumberGenerator) -> Dictionary:
	var stem := func(H: float, r0: float, r1: float, bend: float) -> ArrayMesh:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for s in 5:
			for i in 6:
				var f := func(u: float, k: int) -> Array:
					var c := Vector3(cos(k * TAU / 6), 0, sin(k * TAU / 6))
					return [Vector3(bend * sin(u * 2.4), u * H - 0.5, 0.3 * u) + c * (r0 * (0.55 + 0.45 * pow(1 - u, 3.0)) * lerpf(1.0, 0.75, u) * (1.0 + 0.9 * pow(maxf(0.0, 1 - u * 3.2), 2.0) * (0.6 + 0.4 * cos(k * 2.0))) + r1 * 0.3), c, Vector2(k / 6.0, u * H * 0.30)]
				var a: Array = f.call(s / 5.0, i)
				var b: Array = f.call(s / 5.0, i + 1)
				var c2: Array = f.call((s + 1) / 5.0, i)
				var d: Array = f.call((s + 1) / 5.0, i + 1)
				for q in [a, d, c2, a, b, d]:
					st.set_normal(q[1])
					st.set_uv(q[2])
					st.set_uv2(Vector2.ZERO)
					st.add_vertex(q[0])
		return st.commit()
	var pm := palm_mesh(r)
	var crown := leaf_mesh([[0.2, 7.0, 0.1, 2.3], [2.1, 5.7, 0.7, 1.9], [-1.9, 5.9, 0.6, 2.0], [0.4, 5.5, -2.0, 1.9], [-0.6, 5.2, 2.1, 1.7], [0.2, 5.6, 0.0, 2.2]], r, 7)
	var soft := leaf_mesh([[0.2, 5.4, 0.1, 2.1], [2.1, 4.5, 0.7, 1.75], [-2.0, 4.7, 0.5, 1.8], [0.4, 4.3, -2.0, 1.75], [-0.7, 4.0, 2.0, 1.55], [0.2, 4.4, 0.0, 2.0]], r, 7)
	var cone := []
	for i in 8:
		var u := i / 7.0
		var rr := lerpf(2.2, 0.42, u)
		for k in int([4, 4, 3, 3, 3, 1, 1, 1][i]):
			var a: float = k * TAU / (4.0 if i < 2 else 3.0) + i * 0.8
			var off := 0.55 if i < 5 else 0.0
			cone.append([cos(a) * rr * off, 1.2 + u * 5.8, sin(a) * rr * off, rr * (0.80 if i < 5 else 1.15)])
	var spire := []
	for i in 8:
		spire.append([0.06 * sin(i * 2.0), 1.0 + i * 0.72, 0.06 * cos(i * 2.0), [0.72, 0.90, 0.94, 0.90, 0.82, 0.70, 0.56, 0.40][i]])
	var bush := leaf_mesh([[0, 0.45, 0, 0.75], [0.55, 0.3, 0.2, 0.5]], r, 6)
	var low := leaf_mesh([[0, 0.3, 0, 0.5], [0.45, 0.2, 0.2, 0.36], [-0.4, 0.22, 0.1, 0.36]], r, 5)
	var heli := leaf_mesh([[0, 0.55, 0, 0.7], [0.6, 0.6, 0.3, 0.6], [-0.5, 0.7, 0.2, 0.55]], r, 5)
	var blades := leaf_mesh([[0, 0.7, 0, 0.9]], r, 6)
	var snowy: bool = W0.ground[0] == "snow"
	return {"palm": [pm[0], "bark", pm[1], ["frond"]], "tree": [stem.call(6.0, 0.55, 0.22, 0.4), "bark", crown, ["leaf_dark", "leaf"]], "sakura": [stem.call(4.8, 0.4, 0.17, 0.5), "bark", soft, ["sakura"]], "autumn": [stem.call(5.0, 0.42, 0.18, 0.3), "bark", soft, ["autumn"]], "olive": [stem.call(4.6, 0.4, 0.2, 0.6), "bark", soft, ["dryleaf"]],
		"pine": [stem.call(2.4, 0.24, 0.16, 0.0), "bark", leaf_mesh(cone, r, 4), ["pinesnow" if snowy else "pine"]], "cypress": [stem.call(1.6, 0.14, 0.1, 0.0), "bark", leaf_mesh(spire, r, 5), ["cypress"]],
		"bush": [null, "", bush, ["leaf", "leaf_mix", "leaf_dark", "leaf_vine"]], "snowbush": [null, "", bush, ["pinesnow"]], "drybush": [null, "", low, ["dryleaf"]], "autumnb": [null, "", low, ["autumn"]], "flower": [null, "", low, ["leaf_mix", "leaf_vine"]], "rose": [null, "", low, ["leaf_mix"]], "helico": [null, "", heli, ["heliconia"]], "reed": [null, "", blades, ["reed"]]}

func grow() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 8
	var T := species(r)
	var made := {}
	var parts := func(k: String, v: int) -> Array:
		var key := "%s%d" % [k, v]
		if not made.has(key):
			var q: Array = T[k]
			var tr: ArrayMesh = null
			if q[0]:
				var A: Array = q[0].surface_get_arrays(0)
				var u2 := PackedVector2Array()
				u2.resize(A[Mesh.ARRAY_VERTEX].size())
				u2.fill(Vector2(layer(tex_list, q[1]) + 0.3, 0.3))
				A[Mesh.ARRAY_TEX_UV2] = u2
				var cs := PackedColorArray()
				cs.resize(u2.size())
				cs.fill(Color(1, 1, 1, 0) if k != "palm" else Color(1.0, 0.90, 0.78, 0))
				A[Mesh.ARRAY_COLOR] = cs
				tr = indexed(A)
			var far2: ArrayMesh = null
			var fk: String = "far_" + ("pinesnow" if q[3][0] == "pinesnow" else k)
			if q[0] and tex(fk):
				# from far away a tree is two crossed paintings of itself
				var st := SurfaceTool.new()
				st.begin(Mesh.PRIMITIVE_TRIANGLES)
				var H: float = FAR_SIZE[k]
				var lay := layer(leaf_list, fk + ("" if v == 0 or not tex(fk + str(v)) else str(v)))
				for c in 2:
					var d := Vector3(cos(c * PI / 2), 0, sin(c * PI / 2)) * H * 0.5
					for j in [[-1, 0], [1, 0], [1, 1], [-1, 0], [1, 1], [-1, 1]]:
						st.set_normal(Vector3(0, 1, 0))
						st.set_uv(Vector2(j[0] * 0.5 + 0.5, 1.0 - j[1]))
						st.set_uv2(Vector2(lay, 0))
						st.set_color(Color(0.94, 0.0, 0))
						st.add_vertex(d * j[0] + Vector3(0, H * j[1] - 0.4, 0))
				st.index()
				far2 = st.commit()
			made[key] = [tr, leafy_mesh(q[2], q[3][v]), far2]
		return made[key]
	for k in W0.veg:
		for v in W0.veg[k]:
			var at := Vector3(v[0], v[1], v[2])
			var x3 := Transform3D(Basis(Vector3.UP, v[3]).scaled(Vector3.ONE * v[4]), at)
			if T.has(k):
				var kinds: Array = T[k][3]
				var pick := absi(hash(Vector2i(int(v[0] / 14.0), int(v[2] / 14.0)))) % kinds.size()
				var q: Array = parts.call(k, pick)
				if q[0]:
					pile("trunk", q[0], x3, PLOT)
					pile("near", q[1], x3, PLOT)
					if q[2]:
						pile("far", q[2], x3, PLOT)
				else:
					pile("low", q[1], x3, PLOT)
			elif stones.has(k):
				pile("trunk" if k == "rock0" else "kit", stones[k], x3, PLOT if k == "rock0" else 130.0)
			match k:
				"palm": add_solid("cyl", v[0], v[2], 0.26, 0, 0, v[1] - 2, v[1] + 6)
				"tree", "sakura", "autumn", "olive", "pine", "cypress": add_solid("cyl", v[0], v[2], 0.4 * v[4], 0, 0, v[1] - 2, v[1] + 6)
				"rock1": add_solid("cyl", v[0], v[2], 1.45 * v[4], 0, 0, v[1] - 2, v[1] + 2.1 * v[4])
				"rock2": decks_round.append([Vector2(v[0], v[2]), 2.0 * v[4], v[1] + 1.22 * v[4]])
	layer(leaf_list, "tuft")
	layer(leaf_list, "tuftf")
	lay_piles()
	stones.clear()
	if W0.ground[0] == "snow" or id == "egypt":
		return
	var gs := SurfaceTool.new()
	gs.begin(Mesh.PRIMITIVE_TRIANGLES)
	for k in 3:
		var a := k * PI / 3
		var u := Vector3(cos(a), 0, sin(a)) * 0.40
		for q in [[-1, 0], [1, 0], [1, 1], [-1, 0], [1, 1], [-1, 1]]:
			gs.set_normal(Vector3(0, 1, 0.1).normalized())
			gs.set_uv(Vector2(q[0] * 0.5 + 0.5, 1.0 - q[1]))
			gs.set_uv2(Vector2(leaf_list.find("tuftf" if k == 0 and false else "tuft"), 0))
			gs.set_color(Color(0.86 + 0.14 * q[1], q[1] * 0.4, 0))
			gs.add_vertex(u * q[0] + Vector3(0, 0.50 * q[1] - 0.04, 0))
	grass = many(gs.commit(), [], leaf_mat, 0, false)
	grass.multimesh.use_colors = true
	grass.multimesh.use_custom_data = true
	grass.multimesh.instance_count = 1500
	grass.custom_aabb = AABB(Vector3(-600, -50, -600), Vector3(1200, 200, 1200))

const FAR_SIZE := {"palm": 9.6, "tree": 10.4, "sakura": 8.8, "autumn": 8.8, "olive": 8.8, "pine": 9.2, "cypress": 7.6}

func grass_patch() -> void:
	if not grass or room != "" or grass_at.distance_to(pos) < 7:
		return
	grass_at = pos
	var mm := grass.multimesh
	var gr: int = [21, 17, 12, 8, 5][level]
	var k := 0
	var c := 1.55
	var bi := int(floor(pos.x / c))
	var bj := int(floor(pos.z / c))
	for j in range(bj - gr, bj + gr + 1):
		for i in range(bi - gr, bi + gr + 1):
			if k >= mm.instance_count:
				break
			var h := hash(Vector2i(i, j))
			var x2 := (i + (h % 97) / 97.0) * c
			var z2 := (j + ((h / 97) % 89) / 89.0) * c
			var s := ground_at(x2, z2)
			if s.r < 0.6 or s.b > 0.2 or s.a < 0.6:
				continue
			if mm.use_custom_data:
				mm.set_instance_custom_data(k, Color(float(h % 11 == 0), 0, 0, 0))
				mm.set_instance_color(k, Color.WHITE)
			mm.set_instance_transform(k, Transform3D(Basis(Vector3.UP, h % 7).scaled(Vector3(0.7 + (h % 13) / 13.0, 0.45 + (h % 17) / 17.0, 0.7 + (h % 13) / 13.0)), Vector3(x2, hgt(x2, z2), z2)))
			k += 1
	mm.visible_instance_count = k

func night_tint() -> void:
	var k := smoothstep(0.6, 0.95, tod)
	var bright: float = {"norway": 0.66, "egypt": 0.70, "baghdad": 0.74, "mexico": 0.86, "maldives": 0.84, "florence": 0.84}.get(id, 0.92)
	sun.light_energy *= lerpf(bright, 1.0, k)
	env.ambient_light_energy *= lerpf(lerpf(bright, 1.0, 0.35), 1.12, k)
	if k <= 0 or not look.has("top"):
		return
	sky.set_shader_parameter("top", Color("070f33").lerp(Color(look.top), 1).lerp(Color("4a4fa6"), 1 - k) if false else Color(look.top).lightened(0.25 * (1 - k)))
	sky.set_shader_parameter("hor", Color(look.hor).lerp(Color("c46a8f"), (1 - k) * 0.8))
	sea.set_shader_parameter("top", Color(look.top))
	sea.set_shader_parameter("hor", Color(look.hor))
	env.fog_light_color = Color(look.hor).darkened(0.12)
	env.ambient_light_color = env.ambient_light_color.lerp(Color(look.amb), k)
	sky.set_shader_parameter("lo", Color(look.top).lightened(0.12))
	sky.set_shader_parameter("hi", Color(look.hor).lightened(0.35))

# ------------------------------------------------------------ people

func detail(nd: Node3D, d: float) -> void:
	var k := 0 if d < 13 else (1 if d < 24 else 2)
	if int(nd.get_meta("lod", -1)) == k:
		return
	nd.set_meta("lod", k)
	if nd.human:
		nd.skin_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if k < 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		return
	for q in nd.parts.values():
		q.material_override = crowd_near if k == 0 else crowd_far
		q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if k < 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func someone(model: String, at: Array, yaw := 0.0) -> Node3D:
	var p: Node3D = Hero3.new()
	add_child(p)
	if not crowd_near:
		crowd_near = person_mat()
		crowd_far = person_mat()
		crowd_far.next_pass = null
	p.setup(model, crowd_near)
	p.roam = true
	p.position = Vector3(at[0], top(Vector3(at[0], hgt(at[0], at[1]) + 3, at[1])), at[1])
	p.heading = yaw
	p.rotation.y = yaw
	p.scale = Vector3.ONE * (0.86 if model in Lore.KIDS and not p.human else 1.0)
	return p

func cast() -> void:
	hero = Hero3.new()
	add_child(hero)
	hero.setup(Game.data.hero, person_mat(), true)
	hero.roam = true
	for a in W0.folk:
		folk.append({"n": null, "model": a[0], "at": [a[1], a[2]], "yaw": a[3], "say": a[4], "to": Vector3.ZERO, "wait": randf() * 5, "walk": false, "i": 0})
	for i in W0.town.size():
		folk.append({"n": null, "model": W0.guests[i % W0.guests.size()], "at": W0.town[i], "yaw": randf() * 6, "say": [], "to": Vector3.ZERO, "wait": randf() * 5, "walk": true, "i": 0})
	for f in folk:
		if Hero3.is_human(f.model):
			Hero3.person(f.model)
		else:
			Hero3.shapes(f.model)
	name_folk()
	for f in W0.foes:
		foes.append(make_foe(f[0], Vector3(f[1], 0, f[2])))
		if Hero3.is_human(foes[-1].model):
			Hero3.person(foes[-1].model)
		elif ResourceLoader.exists("res://world/mon/%s.glb" % foes[-1].model):
			Hero3.shapes(foes[-1].model)
	if "keeper" in Game.data.friends:
		pal = little_keeper()
	var spots: Array = W0.gems
	for i in 4:
		var q: Array = spots[(i * 3 + 1) % spots.size()]
		var e := little_keeper()
		e.position = Vector3(q[0] + 5, 0, q[1] + 4)
		e.position.y = hgt(e.position.x, e.position.z)
		peeks.append(e)

## Everybody has a name. A child who looks like your own traveller becomes someone else.
func name_folk() -> void:
	var F: Dictionary = Lore.NAMES[id]
	var used := {"f": 0, "m": 0}
	for f in folk:
		if f.model == Game.data.hero:
			f.model = "leo" if Game.data.hero != "leo" else "finn"
			Hero3.person(f.model)
		if f.model in Lore.KIDS:
			f.name = Lore.HEROES[f.model].name
		elif f.model in ["mum", "dad"]:
			f.name = f.model.capitalize()
		else:
			var g := "f" if f.model in Lore.WOMEN else "m"
			f.name = F[g][used[g] % F[g].size()]
			used[g] += 1

func little_keeper() -> Node3D:
	var b := Node3D.new()
	add_child(b)
	var body := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.24
	sm.height = 0.44
	body.mesh = sm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color("120d20")
	m.roughness = 1.0
	body.material_override = m
	body.position.y = 0.22
	b.add_child(body)
	for s in [-1.0, 1.0]:
		var ear := MeshInstance3D.new()
		var c := CylinderMesh.new()
		c.top_radius = 0.0
		c.bottom_radius = 0.07
		c.height = 0.2
		ear.mesh = c
		ear.material_override = m
		ear.position = Vector3(0, 0.46, 0.11 * s)
		ear.rotation.x = 0.35 * s
		b.add_child(ear)
		var e := MeshInstance3D.new()
		var q := SphereMesh.new()
		q.radius = 0.055
		q.height = 0.13
		e.mesh = q
		var g := StandardMaterial3D.new()
		g.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		g.albedo_color = Color(1.9, 1.8, 1.0)
		e.material_override = g
		e.position = Vector3(0.2, 0.26, 0.085 * s)
		b.add_child(e)
	return b

func crowd(step_t: float) -> void:
	var beat := Engine.get_process_frames()
	var idx := 0
	var see: float = [26.0, 54.0, 74.0][clampi(int(Game.data.people), 0, 2)] * [1.0, 0.75, 0.5][Game.light]
	for f in folk:
		idx += 1
		var dt := step_t
		var at := Vector2(f.at[0], f.at[1])
		var d := at.distance_to(Vector2(pos.x, pos.z))
		if d > see or is_night or room != "":
			if f.n and (d > see + 10.0 or is_night):
				f.n.queue_free()
				f.n = null
			elif f.n:
				f.n.visible = room == ""
			continue
		if not f.n:
			f.n = someone(f.model, f.at, f.yaw)
			f.to = f.n.position
		var nd: Node3D = f.n
		nd.visible = true
		detail(nd, d)
		if d > 20:      # far people think only every third frame
			if (beat + idx) % 3 != 0:
				continue
			dt *= 3.0
		if not f.walk:
			nd.pose("idle")
			if d < 4.5:
				nd.heading = atan2(-(pos.z - nd.position.z), pos.x - nd.position.x)
			if d < 40:
				nd.apply(dt)
			continue
		var v: Vector3 = f.to - nd.position
		v.y = 0
		if v.length() < 0.5:
			f.wait -= dt
			nd.pose("idle")
			nd.speed = 0
			if f.wait < 0:
				f.wait = randf_range(1, 7)
				var a: Array = W0.town.pick_random()
				if Vector2(a[0], a[1]).distance_to(at) < 60:
					f.to = Vector3(a[0], 0, a[1])
		else:
			var np: Vector3 = push(nd.position + v.normalized() * 1.25 * dt, 0.4)
			np.y = top(np + Vector3(0, 0.5, 0))
			if np.distance_to(nd.position) < 0.3 * dt:
				f.to = nd.position
			nd.position = np
			f.at = [np.x, np.z]
			nd.heading = atan2(-v.z, v.x)
			nd.speed = 1.2
			nd.phase += dt * 1.25 / 0.2
			nd.stride(0)
		if d < 45:
			nd.apply(dt)

# ------------------------------------------------------------ coins, gems, drops

# ------------------------------------------------------------ living extras: gears, carpets, ribbons of light, steam

const MOON_AT := {"maldives": 0.5, "norway": 1.9, "brazil": 3.5, "egypt": -1.95, "baghdad": 3.45, "florence": 3.42, "mexico": -2.62, "japan": 3.6, "london": 1.35, "home": 3.45}
var turning := []                 # [node, speed] or [node, centre, radius, speed, phase]
var alive := {}

func ribbon(st: SurfaceTool, pts: Array, wide: float, seed2: float) -> void:
	var k := pts.size()
	for i in k - 1:
		var q := []
		for j in 2:
			var a: Vector3 = pts[i + j]
			var d: Vector3 = ((pts[mini(i + j + 1, k - 1)] as Vector3) - (pts[maxi(i + j - 1, 0)] as Vector3)).normalized()
			var u := float(i + j) / (k - 1)
			for s in 2:
				q.append([a, Vector2(u, s), d, wide * (0.30 + 0.70 * sin(PI * minf(1.0, u * 1.1)))])
		for c in [0, 1, 2, 1, 3, 2]:
			st.set_uv(q[c][1])
			st.set_uv2(Vector2(seed2, q[c][3]))
			st.set_normal(q[c][2])
			st.add_vertex(q[c][0])

## A band of light that always turns its broad side to you.
func glow_ribbon(st: SurfaceTool, c: Color, k := 1.0) -> MeshInstance3D:
	var m := ShaderMaterial.new()
	m.shader = shader("shader_type spatial;\nrender_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;\nuniform sampler2D waves : repeat_enable, filter_linear_mipmap; uniform vec3 c : source_color; uniform float k=1.; global uniform float night_g;\nvoid vertex(){ float s=UV2.x; vec3 p=VERTEX; p.y+=sin(TIME*.8+UV.x*5.+s)*.30*UV.x; p.x+=sin(TIME*.6+UV.x*4.+s*2.)*.35*UV.x; vec3 eye=(inverse(MODEL_MATRIX)*vec4(CAMERA_POSITION_WORLD,1.)).xyz; vec3 side=normalize(cross(normalize(eye-p),NORMAL)+vec3(0.,.001,0.)); VERTEX=p+side*(UV.y*2.-1.)*UV2.y; }\nvoid fragment(){ float e=1.-abs(UV.y*2.-1.); float a=texture(waves,vec2(UV.x*.5-TIME*.05+UV2.x,UV.y*.10+UV2.x*.3)).r; float b=texture(waves,vec2(UV.x*.22-TIME*.07,UV.y*.22+UV2.x)).r; float line=pow(e,5.)*.9+smoothstep(.10,.0,abs(UV.y-.5-.32*(b-.5)*2.))*.7; float body=smoothstep(.0,.75,e)*(.25+.75*smoothstep(.35,.75,a)); float f=smoothstep(.0,.10,UV.x)*smoothstep(1.,.60,UV.x); ALBEDO=(c*(body*.75+line)+vec3(1.)*line*line*.18)*f*k*night_g; }")
	m.set_shader_parameter("waves", tex("waves"))
	m.set_shader_parameter("c", c)
	m.set_shader_parameter("k", k)
	var n2 := MeshInstance3D.new()
	n2.mesh = st.commit()
	n2.material_override = m
	n2.extra_cull_margin = 4.0
	n2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n2

func live(nm: String, p: Vector3, s: float) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = alive[nm]
	m.material_override = solid_mat
	m.position = p
	m.scale = Vector3.ONE * s
	add_child(m)
	return m

func make_magic() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 21
	if id == "baghdad":
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var tops: Array = W0.place.filter(func(q): return String(q[0]).begins_with("souq"))
		for i in mini(20, tops.size()):
			var q: Array = tops[(i * 7) % tops.size()]
			var a := Vector3(q[1], q[2] + 5.0, q[3])
			var pts := []
			var turn := r.randf() * TAU
			for j in 15:
				var u := j / 14.0
				pts.append(a + Vector3(cos(turn) * u * 9 + sin(u * 8 + turn) * 2.2, u * 11 + sin(u * 6.0) * 0.8, sin(turn) * u * 9 + cos(u * 7 + turn) * 2.2))
			ribbon(st, pts, 1.3, r.randf() * 6)
		add_child(glow_ribbon(st, Color("a84cff"), 0.85))
		for i in 6:
			var c := live("flycarpet", Vector3(0, 0, 0), 1.7)
			var tr := SurfaceTool.new()
			tr.begin(Mesh.PRIMITIVE_TRIANGLES)
			var pts := []
			for j in 12:
				var u := j / 11.0
				pts.append(Vector3(-1.6 - u * 9.0, sin(u * 7) * 0.5, sin(u * 4) * 0.8))
			ribbon(tr, pts, 0.8, i)
			c.add_child(glow_ribbon(tr, Color("ffc24a"), 1.1))
			turning.append([c, Vector3(r.randf_range(-40, 40), r.randf_range(17, 32), r.randf_range(-60, 30)), r.randf_range(24, 60), r.randf_range(0.05, 0.10) * (1.0 if i % 2 else -1.0), r.randf() * TAU])
	elif id == "florence":
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for q in W0.get("deco", []):
			if q[0] != "gframe":
				continue
			var b := Basis(Vector3.UP, q[4])
			var a := Vector3(q[1], q[2] + 2.3, q[3])
			for s in 2:
				var pts := []
				for j in 13:
					var u := j / 12.0
					pts.append(a + b * Vector3((sin(u * 5.0 + s * 2) * 1.8 + (s * 2 - 1) * u * 4.0), sin(u * 7.0 + s) * 0.7 + u * 1.2 * (s * 2 - 1), 0.3 + u * 6.5))
				ribbon(st, pts, 0.55, r.randf() * 6)
		add_child(glow_ribbon(st, Color("ffc85a"), 1.2))
	elif id == "london":
		var at := Vector3(50, 0, -46)
		for i in 9:
			var a := i * 0.75 + 0.3
			var d := 34.0 + 16.0 * (i % 3)
			var g := live("gear", at + Vector3(cos(a) * d, 46 + (i * 13) % 24, sin(a) * d), [2.2, 3.6, 1.5][i % 3])
			g.rotation = Vector3(r.randf_range(-0.3, 0.3), atan2(-cos(a), -sin(a)) + r.randf_range(-0.5, 0.5), 0)
			turning.append([g, (0.16 if i % 2 else -0.11)])
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for s in 4:
			var pts := []
			for j in 22:
				var u := j / 21.0
				var a := s * PI / 2 + u * 4.2
				pts.append(at + Vector3(cos(a) * (7.5 + u * 6), 24 + u * 34, sin(a) * (7.5 + u * 6)))
			ribbon(st, pts, 2.2, s)
		add_child(glow_ribbon(st, Color("ffd070"), 0.9))
	elif id == "japan":
		var pf := CPUParticles3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(3.4, 3.4)
		pf.mesh = qm
		var m := ShaderMaterial.new()
		m.shader = shader("shader_type spatial;\nrender_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;\nuniform sampler2D waves : repeat_enable; global uniform float night_g; varying vec4 k;\nvoid vertex(){ k=COLOR; MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0]*length(MODEL_MATRIX[0].xyz),INV_VIEW_MATRIX[1]*length(MODEL_MATRIX[0].xyz),INV_VIEW_MATRIX[2],MODEL_MATRIX[3]); }\nvoid fragment(){ vec2 u=UV*2.-1.; float w=texture(waves,UV*.35+k.r).r; float a=smoothstep(1.,.45,length(u)+w*.35); ALBEDO=mix(vec3(.80,.86,.94),vec3(1.),smoothstep(.6,-.7,u.y+w*.4))*mix(1.,.62,night_g); ALPHA=a*.62*k.a; }")
		m.set_shader_parameter("waves", tex("waves"))
		pf.material_override = m
		pf.amount = 16
		pf.lifetime = 5.0
		pf.preprocess = 5.0
		pf.direction = Vector3(0.6, 1, 0)
		pf.spread = 14
		pf.gravity = Vector3(0.5, 0.25, 0)
		pf.initial_velocity_min = 1.6
		pf.initial_velocity_max = 2.4
		pf.scale_amount_curve = curve([[0, 0.25], [1, 1.5]])
		var g2 := Gradient.new()
		g2.set_color(0, Color(0.2, 1, 1, 1))
		g2.set_color(1, Color(0.8, 1, 1, 0))
		pf.color_ramp = g2
		pf.position = Vector3(-22 - 6.4 * 1.15, 5.6 + 5.6, -19.5)
		add_child(pf)

func turn_magic(dt: float) -> void:
	for q in turning:
		if q.size() == 2:
			q[0].rotate_object_local(Vector3(0, 0, 1), q[1] * dt)
		else:
			var a: float = q[4] + t * q[3]
			var c: Vector3 = q[1]
			q[0].position = c + Vector3(cos(a) * q[2], sin(t * 0.7 + q[4]) * 1.4, sin(a) * q[2])
			q[0].rotation = Vector3(0, -a - PI / 2 if q[3] > 0 else -a + PI / 2, 0.08 * sin(t * 1.1 + q[4]))

func scatter_money() -> void:
	var glint := "shader_type spatial;\nrender_mode specular_disabled;\nuniform vec3 c:source_color; uniform vec3 hi:source_color; uniform float night=0.; uniform float midnight=0.; uniform sampler2D lamps;\nvoid vertex(){ vec3 o=MODEL_MATRIX[3].xyz; float a=TIME*2.4+o.x*.7+o.z*.4; mat2 r=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a))); VERTEX.xz=r*VERTEX.xz; NORMAL.xz=r*NORMAL.xz; VERTEX.y+=.09*sin(TIME*2.+o.x); }\nvoid fragment(){ float f=pow(1.-abs(dot(NORMAL,VIEW)),2.); ALBEDO=c*.7; EMISSION=c*(.38+.25*night)+hi*(f*.6+smoothstep(.96,1.,sin(TIME*3.+VERTEX.x*9.))*.5); ROUGHNESS=1.; }"
	spin_mat = ShaderMaterial.new()
	spin_mat.shader = shader(glint)
	spin_mat.set_shader_parameter("c", Color("ffbe2e"))
	spin_mat.set_shader_parameter("hi", Color("fff2b8"))
	keep(spin_mat)
	gem_mat = ShaderMaterial.new()
	gem_mat.shader = shader(glint)
	gem_mat.set_shader_parameter("c", Color("35b4ff"))
	gem_mat.set_shader_parameter("hi", Color("dff6ff"))
	keep(gem_mat)
	# stand the coin on its edge
	var st := SurfaceTool.new()
	for i in kit_mesh.i_coin.get_surface_count():
		st.append_from(kit_mesh.i_coin, i, Transform3D(Basis(Vector3(0, 0, 1), PI / 2).scaled(Vector3.ONE * 1.05), Vector3.ZERO))
	var cm := st.commit()
	kit_mesh["coin_up"] = cm
	var xs := []
	for i in W0.coins.size():
		var c: Array = W0.coins[i]
		var p := Vector3(c[0], 0, c[1])
		p.y = maxf(top(Vector3(p.x, hgt(p.x, p.z) + 9, p.z)), -0.6) + 0.62
		xs.append(Transform3D(Basis.IDENTITY, p))
		var k := Vector2i(int(floor(p.x / 6)), int(floor(p.z / 6)))
		if not coin_grid.has(k):
			coin_grid[k] = []
		if i in taken:
			xs[-1] = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.0001), p)
		else:
			coin_grid[k].append([i, p])
	coin_mm = many(cm, xs, spin_mat, 0, false)
	for i in W0.gems.size():
		if i in P.gems:
			continue
		var g: Array = W0.gems[i]
		var y := maxf(top(Vector3(g[0], hgt(g[0], g[1]) + 9, g[1])), -0.5) + 0.8
		gem_nodes.append([i, gem_at(Vector3(g[0], y, g[1]))])
	for i in 44:
		var d := MeshInstance3D.new()
		d.hide()
		d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(d)
		drops.append([d, Vector3.ZERO, 0.0, ""])

func gem_at(p: Vector3) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = kit_mesh.i_gemc
	m.material_override = gem_mat
	m.position = p
	m.scale = Vector3.ONE * 1.5
	add_child(m)
	return m

func earn(c: int, g: int) -> void:
	Game.data.coins += c
	Game.data.gems += g
	coins_here += c
	hud.pop = 1.0

func spill(p: Vector3, c: int, g: int) -> void:
	for d in drops:
		if c + g <= 0:
			return
		if d[2] <= 0:
			d[3] = "gem" if g > 0 else "coin"
			d[0].mesh = kit_mesh.i_gemc if g > 0 else kit_mesh.coin_up
			d[0].material_override = gem_mat if g > 0 else spin_mat
			if g > 0:
				g -= 1
			else:
				c -= 1
			d[0].position = p + Vector3(0, 1, 0)
			d[0].show()
			d[1] = Vector3(randfn(0, 1), randf_range(2.5, 4.5), randfn(0, 1)) * Vector3(2.2, 1, 2.2)
			d[2] = 14.0
	earn(c, g)     # nothing is ever lost, even if every drop is in use

## A coin leaves the ground and flies to you.
func fly_in(p: Vector3, kind: String) -> void:
	for d in drops:
		if d[2] <= 0:
			d[3] = kind
			d[0].mesh = kit_mesh.coin_up
			d[0].material_override = spin_mat
			d[0].position = p
			d[0].show()
			d[1] = Vector3.ZERO
			d[2] = 13.2
			return
	earn(2 if has_gift("double") else 1, 0)

func money(dt: float) -> void:
	var reach = 1.5 * (1.0 + 0.5 * Game.data.up.magnet) * perk("magnet", 1.8)
	var pull := has_gift("magnet")
	var worth := 2 if has_gift("double") else 1
	if pull:
		reach = 16.0
	var c := Vector2i(int(floor(pos.x / 6)), int(floor(pos.z / 6)))
	var far2 := 3 if pull else 1
	for j in range(-far2, far2 + 1):
		for i in range(-far2, far2 + 1):
			var k := c + Vector2i(i, j)
			if not coin_grid.has(k):
				continue
			var l: Array = coin_grid[k]
			for q in range(l.size() - 1, -1, -1):
				var p: Vector3 = l[q][1]
				if Vector2(p.x - pos.x, p.z - pos.z).length() < reach and absf(p.y - pos.y - 0.7) < (2.2 if not pull else 9.0):
					coin_mm.multimesh.set_instance_transform(l[q][0], Transform3D(Basis.IDENTITY.scaled(Vector3.ZERO), p))
					taken.append(l[q][0])
					l.remove_at(q)
					if pull and p.distance_to(pos) > 2.0:
						fly_in(p, "coin")
						continue
					earn(worth, 0)
					Game.play("pickup", 1.25 + randf() * 0.12)
					burst(p, 3, Color(2, 1.6, 0.5), 1.6)
	for q in range(gem_nodes.size() - 1, -1, -1):
		var m: MeshInstance3D = gem_nodes[q][1]
		if pull and m.position.distance_to(pos) < 16:
			m.position = m.position.move_toward(pos + Vector3(0, 0.8, 0), dt * 24)
		if m.position.distance_to(pos + Vector3(0, 0.8, 0)) < (reach if not pull else 1.5) + 0.3:
			if gem_nodes[q][0] >= 0:
				P.gems.append(gem_nodes[q][0])
			m.queue_free()
			gem_nodes.remove_at(q)
			earn(0, 2 if perk("lucky", 2.0) > 1 else 1)
			Game.play("chime", 1.4)
			burst(m.position, 14, Color(0.5, 1.6, 2.2), 3)
			Game.save_game()
	for d in drops:
		if d[2] <= 0:
			continue
		d[2] -= dt
		var n2: MeshInstance3D = d[0]
		var to := pos + Vector3(0, 0.9, 0) - n2.position
		if d[2] < 13.3 and (to.length() < 7.0 or pull or d[2] < 0.9):
			n2.position += to.normalized() * minf(to.length(), dt * (13 if not pull else 26))
		else:
			d[1].y -= 14 * dt
			n2.position += d[1] * dt
			var g := top(n2.position + Vector3(0, 0.6, 0)) + 0.4
			if n2.position.y < g:
				n2.position.y = g
				d[1] = Vector3.ZERO
		if to.length() < 0.7 or d[2] <= 0:
			d[2] = 0.0
			n2.hide()
			if d[3] == "gem":
				earn(0, 1)
				Game.play("chime", 1.6)
			else:
				earn(worth, 0)
				Game.play("pickup", 1.4)

# ------------------------------------------------------------ souvenirs, weapons and the people who know where they are

func item_name(i: String) -> String:
	return ("w_" if kit_mesh.has("w_" + i) else "i_") + i

func thing(mesh_name: String, p: Vector3, s := 1.6) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = kit_mesh.get(mesh_name, kit_mesh.get("i_orb"))
	m.position = p
	m.scale = Vector3.ONE * s
	add_child(m)
	return m

## A torn piece of paper instead of the stone tablet.
func paper(m: MeshInstance3D) -> void:
	var q := QuadMesh.new()
	q.size = Vector2(0.62, 0.62)
	m.mesh = q
	var pm := StandardMaterial3D.new()
	pm.albedo_texture = load("res://art2d/mapbit.png")
	pm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pm.cull_mode = BaseMaterial3D.CULL_DISABLED
	pm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	pm.alpha_scissor_threshold = 0.5
	m.material_override = pm

var shine_shader: Shader
var ring_shader: Shader
## Rays of light, a glowing ring and rising sparks, so nobody mistakes a treasure for scenery.
func shine(n0: Node3D, c: Color, k := 1.0) -> void:
	if not shine_shader:
		shine_shader = shader("shader_type spatial;\nrender_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;\nuniform vec3 c : source_color; uniform float k = 1.;\nvoid vertex(){ MODELVIEW_MATRIX = VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0]*k, INV_VIEW_MATRIX[1]*k, INV_VIEW_MATRIX[2]*k, MODEL_MATRIX[3]); }\nvoid fragment(){ vec2 p = UV*2.-1.; float r = length(p); float a = atan(p.y,p.x); float ray = pow(abs(sin(a*4.+TIME*.7)),6.)*.6 + pow(abs(sin(a*5.-TIME*.5)),9.)*.6; float g = exp(-r*4.2)*1.1 + ray*smoothstep(1.,.12,r)*.42; float tw = pow(max(0.,sin(TIME*2.6)),14.); g += tw*(smoothstep(.035,0.,abs(p.x))*smoothstep(1.,0.,abs(p.y)) + smoothstep(.035,0.,abs(p.y))*smoothstep(1.,0.,abs(p.x)))*1.3; float q = clamp(g*1.5*(.85+.15*sin(TIME*3.))*smoothstep(1.,.75,r), 0., 1.); ALBEDO = mix(c*vec3(1.25,.95,.35)*1.1, vec3(1.7,1.6,1.25), smoothstep(.55,1.,q)); ALPHA = q; }")
		ring_shader = shader("shader_type spatial;\nrender_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;\nuniform vec3 c : source_color;\nvoid fragment(){ float r = length(UV*2.-1.); float w = fract(TIME*.45); float g = smoothstep(.10,0.,abs(r-w*.95))*(1.-w) + smoothstep(.05,0.,abs(r-.55))*.5 + smoothstep(.6,0.,r)*.25; ALBEDO = c*vec3(1.3,1.,.45)*1.2; ALPHA = clamp(g*1.2, 0., .95); }")
	var q := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(3.2, 3.2)
	q.mesh = qm
	var m := ShaderMaterial.new()
	m.shader = shine_shader
	m.set_shader_parameter("c", c)
	m.set_shader_parameter("k", k)
	q.material_override = m
	q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	q.extra_cull_margin = 3.0
	n0.add_child(q)
	var g := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(2.4, 2.4) * k / n0.scale.x
	g.mesh = pm
	var m2 := ShaderMaterial.new()
	m2.shader = ring_shader
	m2.set_shader_parameter("c", c)
	g.material_override = m2
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var gy := top(n0.position + Vector3(0, 0.3, 0)) + 0.12
	g.position = Vector3(0, clampf((gy - n0.position.y) / n0.scale.x, -2.0, 0.0), 0)
	n0.add_child(g)
	var s := CPUParticles3D.new()
	s.amount = 14
	s.lifetime = 1.6
	s.local_coords = false
	s.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	s.emission_sphere_radius = 0.45 * k
	s.direction = Vector3.UP
	s.spread = 20
	s.gravity = Vector3(0, 0.25, 0)
	s.initial_velocity_min = 0.3
	s.initial_velocity_max = 0.8
	s.scale_amount_min = 0.4
	s.scale_amount_max = 1.0
	var sm := SphereMesh.new()
	sm.radius = 0.034
	sm.height = 0.068
	sm.radial_segments = 6
	sm.rings = 3
	s.mesh = sm
	var mm := StandardMaterial3D.new()
	mm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mm.albedo_color = Color(1.9, 1.5, 0.5) if c.r > 0.9 else Color(0.8, 1.7, 2.0)
	s.material_override = mm
	n0.add_child(s)

func set_finds() -> void:
	for f in W0.finds:
		var q: Dictionary = f.duplicate(true)
		var y := top(Vector3(f.at[0], hgt(f.at[0], f.at[1]) + (22 if f.id == "treasure" and id == "mexico" else 2), f.at[1]))
		q.p = Vector3(f.at[0], y, f.at[1])
		q.told = have(f.id) or f.id in P.told
		q.node = null
		if not have(f.id) and not q.get("inside", false):
			var weapon_kind: bool = f.slot == 3 or (f.slot == 4 and f.id != "treasure")
			q.node = thing("i_gem" if f.id == "treasure" else item_name(f.id), q.p + Vector3(0, 1.75 if f.slot < 3 else 1.45, 0), 1.5 if not weapon_kind else 1.15)
			shine(q.node, Color("ffd76a") if not weapon_kind else Color("8fe0ff"), 1.15)
		finds.append(q)
		var g: Dictionary = q.guide
		var gq := {"f": q, "g": g, "n": null, "p": Vector3(g.at[0], hgt(g.at[0], g.at[1]), g.at[1]), "busy": false}
		if g.type == "stone":
			var s := thing("tablet", gq.p, 1.0)
			s.rotation.y = atan2(pos.x - gq.p.x, pos.z - gq.p.z) if false else 0.4
			add_solid("cyl", gq.p.x, gq.p.z, 0.75, 0, 0, gq.p.y - 2, gq.p.y + 2)
			var c0 := cell(gq.p)
			for off in [Vector2i.ZERO, Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if nav.is_in_boundsv(c0 + off) and nav.get_point_position(c0 + off).distance_to(Vector2(gq.p.x, gq.p.z)) < 1.5:
					nav.set_point_solid(c0 + off)
		guides.append(gq)

func open_guides() -> Array:
	return guides.filter(func(q): return not q.f.told and not have(q.f.id))

func show_guides(dt: float) -> void:
	for q in guides:
		if q.g.type == "stone":
			continue
		var d: float = q.p.distance_to(pos)
		var gone: bool = is_night or d > 95 or room != ""
		if gone:
			if q.n and not (escort.has("q") and escort.q == q):
				q.n.queue_free()
				q.n = null
			continue
		if not q.n:
			q.n = someone(q.g.model, [q.p.x, q.p.z])
		if escort.has("q") and escort.q == q:
			continue
		q.n.pose("idle")
		detail(q.n, d)
		if d < 11 and escort.is_empty():
			q.n.heading = atan2(-(pos.z - q.p.z), pos.x - q.p.x)
			if not q.f.told and not have(q.f.id) and not busy:
				q.n.pose("win" if fmod(t, 5.0) < 1.1 else "idle")
				if not q.get("called", false) and room == "" and errand.is_empty():
					q.called = true
					hud.say(["Hello there! Do you have a moment?", "You there, little traveller! Come closer.", "Oh, a visitor! Come and talk to me."].pick_random(), 3.6, q.g.who)
		if d < 45:
			q.n.apply(dt)
		if not lead_on.is_empty() and lead_on == q:
			lead_on = {}
			start_escort(q)

func day_logic(use: bool, dt: float) -> void:
	if not finishing:
		day_clock += dt
		tod_goal = minf(0.50, day_clock / 900.0 * 0.50)
	show_guides(dt)
	crowd(dt)
	var tip := ""
	var key := "Tap Use" if hud.touch else "Press E"
	for f in finds:
		if f.node:
			f.node.rotation.y += dt * 1.1
			f.node.position.y = f.p.y + (1.75 if f.slot < 3 else 1.45) + 0.08 * sin(t * 2)
			f.node.visible = f.p.distance_to(pos) < 160
			if f.p.distance_to(pos) < 3.0 and absf(f.p.y - pos.y) < 2.4 and not busy:
				tip = "%s to take the %s" % [key, f.name]
				if use:
					use = false
					take(f)
	if tip == "" and not busy:
		for q in guides:
			if q.p.distance_to(pos) < 3.0 and not (escort.has("q") and escort.q == q):
				tip = "%s to %s" % [key, "read the old stone" if q.g.type == "stone" else "talk to %s" % q.g.who]
				if use:
					use = false
					ask_guide(q)
				break
	if tip == "" and not busy:
		for f in folk:
			if f.n and Vector2(f.at[0] - pos.x, f.at[1] - pos.z).length() < 2.4:
				if parcel_for(f):
					tip = "%s to give the parcel to %s" % [key, f.name]
					if use:
						use = false
						give_parcel(f)
					break
				tip = "%s to talk to %s" % [key, f.name]
				if use:
					use = false
					var k: int = f.i % (f.say.size() + 1)
					hud.say(f.say[k] if k < f.say.size() else gossip(), 6.0, f.name)
					f.i += 1
				break
	if not errand.is_empty() and not busy:
		for q in errand.things:
			if q and is_instance_valid(q) and q.visible:
				q.rotation.y += dt
				if Vector2(q.position.x - pos.x, q.position.z - pos.z).length() < 1.7:
					q.hide()
					errand.got += 1
					Game.play("pickup", 1 + errand.got * 0.12)
					burst(q.position + Vector3(0, 0.6, 0), 12, Color(2, 1.7, 0.7), 3)
					aim_goal()
					if errand.got >= errand.need:
						hud.say("Got them all! Take them back to %s." % errand.g.who, 3.4)
	walk_together(dt)
	# with all three souvenirs, the hotel bed comes before a neighbour's front door
	var bed_first := found_count() == 3 and Vector2(W0.bed[0] - pos.x, W0.bed[1] - pos.z).length() < 4.0
	if room == "" and not busy and tip == "" and riding.is_empty() and not bed_first:
		for d in doors:
			if d.p.distance_to(pos) < 1.7:
				tip = "%s to go inside" % key
				if use:
					use = false
					enter_house(d)
				break
	if room == "" and not busy:
		var e := Vector2(W0.secret.enter[0], W0.secret.enter[1])
		if e.distance_to(Vector2(pos.x, pos.z)) < 3.2:
			tip = "%s to step through" % key
			if use:
				use = false
				enter_room()
		if P.secret and at_back_door() and tip == "":
			tip = "%s to use the secret shortcut" % key
			if use:
				use = false
				enter_room(true)
		if tip == "":
			tip = shut_door()
		var bed := Vector2(W0.bed[0], W0.bed[1])
		var sleepy := found_count() == 3 and bed.distance_to(Vector2(pos.x, pos.z)) < 5.0
		if tip == "" and not sleepy and at_hall():
			tip = "%s to go inside" % key
			if use:
				use = false
				halls.enter()
		if halls:
			halls.near(tip)
		if bed.distance_to(Vector2(pos.x, pos.z)) < 5.0 and tip == "":
			tip = "%s to sleep until midnight" % key if found_count() == 3 else "You need all 3 souvenirs before you sleep. The night is dangerous."
			if use and found_count() == 3:
				use = false
				fall_asleep()
	hud.hint = tip if not busy else ""

func ask_guide(q: Dictionary) -> void:
	busy = true
	hud.hint = ""
	var g: Dictionary = q.g
	Game.play("click")
	if have(q.f.id) or q.f.told:
		if g.type == "stone":
			await speak("The stone", g.text)
		elif q.f.get("inside", false) and not have(q.f.id):
			await speak(g.who, g.done)
		elif not escort.is_empty() or have(q.f.id):
			await speak(g.who, ["Enjoy it! And sleep well tonight, if you can.", "The nights are strange here. Keep your souvenirs close."].pick_random())
		elif g.type != "stone":
			await speak(g.who, "Lost? Come, I will show you again.")
			start_escort(q)
		else:
			await speak(g.who, g.get("done", g.get("text", "")))
		busy = false
		return
	match g.type:
		"stone":
			await speak("The stone", g.text)
			tell(q)
			hud.say("You copy the words into your diary.", 3.0)
		"talk":
			if not errand.is_empty() and errand.q == q:
				if errand.got >= errand.need:
					errand = {}
					earn(10, 0)
					Game.play("win")
					await speak(g.who, "You delivered it already? Wonderful! Now it is my turn to help you.")
					await speak(g.who, g.text)
					tell(q)
					start_escort(q)
				else:
					await speak(g.who, "The parcel is for %s. Look %s." % [errand.to.name, from_here(Vector3(errand.to.at[0], 0, errand.to.at[1]))])
			elif not errand.is_empty():
				await speak(g.who, "I see you are already helping someone. Come back after!")
			else:
				var fr := parcel_friend(q)
				if fr.is_empty():
					await speak(g.who, g.text)
					tell(q)
					start_escort(q)
				else:
					await speak(g.who, "Hello! Could you do a small job for me? Please take this parcel to %s, %s. Then I will show you something hidden." % [fr.name, from_here(Vector3(fr.at[0], 0, fr.at[1]))])
					begin_errand(q, [])
		"riddle":
			var a: int = await hud.choose(g.ask, g.opts, g.who)
			if a == int(g.ans):
				Game.play("win")
				earn(5, 0)
				await speak(g.who, g.done)
				tell(q)
				start_escort(q)
			else:
				Game.play("hurt", 1.3)
				await speak(g.who, "Hmm, no. Think about it and ask me again.")
		"lead":
			if not errand.is_empty() and errand.q == q:
				if errand.got >= errand.need:
					for x2 in errand.things:
						x2.queue_free()
					errand = {}
					earn(10, 0)
					Game.play("win")
					await speak(g.who, g.done)
					tell(q)
					if q.f.get("inside", false):
						hud.say("His words are in your diary. Press Tab to read them again.", 4.0)
					else:
						start_escort(q)
				else:
					await speak(g.who, "Any luck? There are %d still out there. They rolled off close to here, I think." % (errand.need - errand.got))
			elif not errand.is_empty():
				await speak(g.who, "I see you are already helping someone. Come back after!")
			else:
				await speak(g.who, g.ask)
				begin_errand(q, [])
	busy = false
	aim_goal()

func parcel_for(f: Dictionary) -> bool:
	return not errand.is_empty() and errand.has("to") and errand.got == 0 and errand.to == f

func give_parcel(f: Dictionary) -> void:
	busy = true
	hud.hint = ""
	await speak(f.name, "A parcel from %s? How kind of you to carry it! Tell %s I say thank you." % [errand.g.who, errand.g.who])
	Game.play("win")
	earn(5, 0)
	errand.got = 1
	busy = false
	aim_goal()

func task_line() -> String:
	var who: String = errand.g.who
	if errand.has("to"):
		return "Take the parcel to %s" % errand.to.name if errand.got == 0 else "Go back to %s" % who
	return "Find the %s for %s     %d / %d" % [errand.g.label, who, errand.got, errand.need] if errand.got < errand.need else "Go back to %s" % who

## Someone in town who is a short walk away from the person who sends the parcel.
func parcel_friend(q: Dictionary) -> Dictionary:
	var best := {}
	var score := 1e9
	for f in folk:
		if f.walk or f.model in Lore.KIDS or f.model in ["mum", "dad"]:
			continue
		var d := Vector2(f.at[0] - q.p.x, f.at[1] - q.p.z).length()
		if absf(d - 45.0) < score and d > 12 and road(q.p, Vector3(f.at[0], 0, f.at[1])).size() > 1:
			score = absf(d - 45.0)
			best = f
	return best

func begin_errand(q: Dictionary, got: Array) -> void:
	var g: Dictionary = q.g
	errand = {"q": q, "g": g, "got": got.size(), "things": [], "need": 1}
	if g.type == "talk":
		errand.to = parcel_friend(q)
		return
	errand.need = g.spots.size()
	for i in g.spots.size():
		var s: Array = g.spots[i]
		var y := top(Vector3(s[0], hgt(s[0], s[1]) + 1.5, s[1]))
		var m := thing(g.thing, Vector3(s[0], y + (0.0 if not g.thing.begins_with("i_") else 0.7), s[1]), 1.0 if not g.thing.begins_with("i_") else 1.7)
		m.visible = not i in got
		shine(m, Color("9fe8ff"), 0.8)
		errand.things.append(m)

func tell(q: Dictionary) -> void:
	q.f.told = true
	if not q.f.id in P.told:
		P.told.append(q.f.id)
	Game.save_game()
	aim_goal()

## A friend you helped walks you all the way there.
func start_escort(q: Dictionary) -> void:
	if not q.n:
		return
	var path := road(q.n.position, q.f.p)
	escort = {"q": q, "g": q.g, "path": path, "i": 0, "wait": 0.0}
	follow = true
	hud.say("You walk together. Move to take over, press E beside %s to walk on together." % q.g.who, 5.0)

func walk_together(dt: float) -> void:
	if escort.is_empty():
		return
	var q: Dictionary = escort.q
	if have(q.f.id):
		q.p = q.n.position if q.n else q.p
		escort = {}
		follow = false
		aim_goal()
		return
	var nd: Node3D = q.n
	if not nd or not is_instance_valid(nd):
		escort = {}
		return
	var gap := nd.position.distance_to(pos)
	if tap(KEY_E, "use2") if false else (not follow and gap < 3 and keys.get("use", false) and not busy):
		follow = true
	if escort.i >= escort.path.size() and not escort.get("said", false):
		escort.said = true
		hud.say("Here we are! Look, it shines right there. That is all I can show you.", 5.0, q.g.who)
	if escort.i >= escort.path.size():
		nd.pose("win" if fmod(t, 4) < 1.2 else "idle")
		nd.speed = 0
		nd.heading = atan2(-(pos.z - nd.position.z), pos.x - nd.position.x)
		q.p = nd.position
		follow = false
	elif gap > 11 or busy:
		nd.pose("idle")
		nd.speed = 0
		nd.heading = atan2(-(pos.z - nd.position.z), pos.x - nd.position.x)
	else:
		var to: Vector2 = escort.path[escort.i]
		var v := Vector3(to.x - nd.position.x, 0, to.y - nd.position.z)
		if v.length() < 1.2:
			escort.i += 1
		else:
			var sp := 6.0 if riding.is_empty() else 8.6
			var np := nd.position + v.normalized() * sp * dt
			np.y = lerpf(nd.position.y, maxf(top(np + Vector3(0, 0.8, 0)), -1.0), minf(1, dt * 14))
			nd.position = np
			nd.heading = atan2(-v.z, v.x)
			nd.speed = sp
			nd.phase += dt * sp / 0.4
			nd.stride(0.75)
	nd.visible = true
	nd.apply(dt)
	if escort.i < escort.path.size():
		q.p = nd.position

func take(f: Dictionary) -> void:
	busy = true
	hud.hint = ""
	posing = true
	hero.pose("reach")
	Game.play("chime")
	await get_tree().create_timer(0.35).timeout
	P.found.append(f.id)
	f.told = true
	var big := "%s" % f.name.to_upper()
	var small: String = f.text
	if f.id == "treasure":
		earn(40, 5)
		small += "     +40 coins  +5 gems"
	elif f.slot < 3:
		earn(15, 0)
		small += "     +15 coins"
	else:
		earn(10, 0)
		small += "     A new weapon for tonight"
	Game.save_game()
	Game.play("win")
	hero.pose("win")
	if room == "delve":
		f.node.scale = Vector3.ONE * 1.5
	burst(f.node.position, 40, Color(2, 1.7, 0.8), 5)
	f.node.position = pos + Vector3(0, 2.3, 0)
	var gone: MeshInstance3D = f.node
	f.node = null
	hud.title(big, small, 3.2)
	best_weapon()
	var a := t
	while t - a < (0.2 if quiet else 2.2):
		gone.rotation.y += 0.05
		await get_tree().process_frame
	gone.queue_free()
	posing = false
	busy = false
	aim_goal()
	if f.id == "lamp":
		await genie.meet()
	if found_count() == 3 and f.slot < 3 and not quiet:
		hud.say("That is all three! Now go to bed at %s. It is %s, close to where you first arrived." % [bed_name(), from_here(Vector3(W0.bed[0], 0, W0.bed[1]))], 9.0)

# ------------------------------------------------------------ the secret place

## The two calm buildings that stand alone (the others share a door with the halls below).
func at_hall() -> bool:
	return halls != null and not halls.joined and riding.is_empty() and halls.door.p.distance_to(pos) < 2.6

func on_land(x2: float, z2: float) -> Vector3:
	return Vector3(x2, top(Vector3(x2, hgt(x2, z2) + 1.5, z2)), z2)

## The far end of the secret way: the spot where you come out, and the arch that stands beside it.
func at_back_door(arch_only := false) -> bool:
	var me := Vector2(pos.x, pos.z)
	var x2 := Vector2(W0.secret.exit[0], W0.secret.exit[1])
	if x2.distance_to(me) < 3.0 and not arch_only:
		return true
	for q in W0.place:
		if q[0] == "portal" and Vector2(q[1], q[3]).distance_to(x2) < 9.0 and Vector2(q[1], q[3]).distance_to(me) < 3.6:
			return true
	return false

## Doors that do not open yet say so, and say why.
func shut_door() -> String:
	if not P.secret and at_back_door(true):
		return "This is only the back door. It opens from the inside. The way in is %s." % W0.secret.hint
	if id == "maldives" and Vector2(pos.x - 210, pos.z + 186).length() < 3.6:
		return "This door is sealed for ever. The other old temple, in the west, is still open."
	return ""

func enter_room(from_exit := false) -> void:
	busy = true
	hud.hint = ""
	Game.play("magic", 0.7)
	await Game.fade_to(1.0, 0.45)
	room = W0.secret.room
	room_from = pos
	var R: Dictionary = Lore.ROOMS[id]
	var s: Array = R.exit if from_exit else R.start
	pos = ROOM + Vector3(s[0], 0.1, s[1])
	pos.y = top(pos + Vector3(0, 3, 0))
	vel = Vector3.ZERO
	cam_yaw = PI if not from_exit else 0.0
	cam_pitch = 0.2
	hero.heading = cam_yaw - PI / 2
	if room_chest.is_empty():
		var c: Array = R.chest
		var at := ROOM + Vector3(c[0], 0, c[1])
		at.y = top(at + Vector3(0, 6, 0))
		thing("chest", at, 1.2)
		room_chest = {"p": at, "n": null}
		if not have("secret"):
			room_chest.n = thing("w_" + W0.secret.item, at + Vector3(0, 1.6, 0), 1.3)
			shine(room_chest.n, Color("ffd76a"), 1.2)
			for q in R.gems:
				gem_nodes.append([-1, gem_at(ROOM + Vector3(q[0], top(ROOM + Vector3(q[0], 6, q[1])) - ROOM.y + 0.9, q[1]))])
		for e in [R.start, R.exit]:
			var o := thing("portal", ROOM + Vector3(e[0], 0, e[1] + (2.2 if e == R.start else -2.2) * signf(e[1] if e[1] != 0 else 1.0)), 0.9)
			o.position.y = top(ROOM + Vector3(e[0], 6, e[1]))
	inside(true)
	orbit(1.0, true)
	aim_goal()
	await Game.fade_to(0.0, 0.5)
	hud.title(W0.secret.title, "A hidden place", 3.0)
	busy = false

func inside(on: bool) -> void:
	sun.visible = not on
	for b in boats:
		b.visible = not on
	if coin_mm:
		coin_mm.visible = not on

func leave_room(shortcut: bool) -> void:
	busy = true
	hud.hint = ""
	Game.play("magic", 0.8)
	await Game.fade_to(1.0, 0.45)
	var e: Array = W0.secret.exit if shortcut else W0.secret.enter
	pos = Vector3(e[0], 0, e[1])
	pos.y = top(Vector3(pos.x, hgt(pos.x, pos.z) + 1, pos.z))
	room = ""
	P.secret = true
	Game.save_game()
	inside(false)
	vel = Vector3.ZERO
	grass_at = Vector3.INF
	orbit(1.0, true)
	await Game.fade_to(0.0, 0.5)
	if shortcut:
		hud.say("The secret way leads right across the map.", 3.4)
	busy = false
	aim_goal()

func room_logic(use: bool, dt: float) -> void:
	var tip := ""
	var key := "Tap Use" if hud.touch else "Press E"
	var R: Dictionary = Lore.ROOMS[id]
	if room_chest.get("n"):
		room_chest.n.rotation.y += dt
		if room_chest.p.distance_to(pos) < 3.2 and not busy:
			tip = "%s to take the %s" % [key, W0.secret.name]
			if use:
				use = false
				var m: MeshInstance3D = room_chest.n
				room_chest.n = null
				P.found.append("secret")
				P.secret = true
				Game.save_game()
				Game.play("win")
				burst(m.position, 50, Color(1.2, 1.9, 2.2), 6)
				m.queue_free()
				hud.title(W0.secret.name.to_upper(), "The secret weapon of this place. Nothing hits harder.", 3.6)
				best_weapon()
				aim_goal()
	var l := pos - ROOM
	for q in [[R.start, false], [R.exit, true]]:
		if Vector2(l.x - q[0][0], l.z - q[0][1]).length() < 2.6 and tip == "" and not busy and (hurry <= 0):
			tip = "%s to %s" % [key, "take the shortcut" if q[1] else "go back"]
			if use:
				leave_room(q[1])
	hud.hint = tip if not busy else ""

# ------------------------------------------------------------ houses you can walk into

const HOUSES := Vector3(3000, 60, 0)
const HOMES := ["houseA", "houseB", "shopA", "shopB", "shopC", "cafe", "cabinA", "cabinB", "cabinC", "cabinD", "cabinE", "stiltA", "stiltB", "stiltC", "stiltD", "mudA", "mudB", "mudC", "mudD", "souqA", "souqB", "souqC", "souqD", "casaA", "casaB", "casaC", "casaD", "casitaA", "casitaB", "casitaC", "casitaD", "machiyaA", "machiyaB", "machiyaC", "machiyaD", "terrA", "terrB", "terrC", "terrD", "terrE", "homehouse", "nbA", "nbB", "nbC", "nbD"]
var doors := []
var home_at := Vector3(3000, 60, 0)
var built := {}
var loot := []
var host: Node3D
var host_name := ""
var host_i := 0
var inside_name := ""
var house_yaw := 0.0
var home_shaders := {}

func make_doors() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 77
	for i in W0.place.size():
		var p: Array = W0.place[i]
		if not p[0] in HOMES or not kit.has(p[0]):
			continue
		var K: Dictionary = kit[p[0]]
		if K.solid.is_empty() or K.solid[0][0] != "box":
			continue
		var b: Array = K.solid[0]
		var t3 := Transform3D(Basis(Vector3.UP, p[4]).scaled(Vector3.ONE * p[5]), Vector3(p[1], p[2], p[3]))
		var best := Vector3.INF
		for dx in [0.0, -1.0, 1.0, -2.0, 2.0]:      # the free piece of front wall
			if absf(dx) > b[3] - 0.6:
				continue
			var q: Vector3 = t3 * Vector3(b[1] + dx, 0, b[2] + b[4] + 0.85)
			q.y = top(Vector3(q.x, p[2] + 2.2, q.z))
			if absf(q.y - p[2]) < 2.6 and q.y > 0.1 and push(q + Vector3(0, 0.1, 0), 0.34).distance_to(q + Vector3(0, 0.1, 0)) < 0.25:
				best = q
				break
		if best != Vector3.INF:
			doors.append({"p": best, "yaw": p[4], "i": i, "kind": p[0], "v": r.randi() % 3})

func enter_house(d: Dictionary) -> void:
	busy = true
	hud.hint = ""
	get_off()
	Game.play("click", 0.7)
	await Game.fade_to(1.0, 0.3)
	room_from = pos
	house_yaw = atan2(sin(d.yaw), cos(d.yaw))
	home_at = HOUSES + Vector3(d.v * 48.0, 0, 0)
	if not built.has(d.v):
		built[d.v] = true
		build_home(d.v)
	room = "house"
	var F: Dictionary = Lore.NAMES[id]
	var women: bool = d.i % 2 == 0
	host_name = F.f[(d.i * 3 + 1) % F.f.size()] if women else F.m[(d.i * 5 + 2) % F.m.size()]
	inside_name = "%s's house" % host_name if not String(d.kind).begins_with("shop") else "%s's shop" % host_name
	pos = home_at + Vector3(0, 0.05, 2.0)
	vel = Vector3.ZERO
	cam_yaw = PI
	cam_pitch = 0.16
	hero.heading = cam_yaw - PI / 2
	hero.rotation.y = hero.heading
	for q in loot:
		q.queue_free()
	loot.clear()
	if not P.has("homes"):
		P.homes = []
	if not d.i in P.homes:
		P.homes.append(d.i)
		var spots := [[-2.6, 0.9], [2.4, 1.5], [0.2, -0.4], [-1.2, -2.0], [2.9, -1.2]]
		for k in 5:
			var m := thing("coin_up" if k < 4 or d.i % 3 > 0 else "i_gemc", home_at + Vector3(spots[k][0], 0.55, spots[k][1]), 1.0 if k < 4 or d.i % 3 > 0 else 1.4)
			m.material_override = spin_mat if k < 4 or d.i % 3 > 0 else gem_mat
			m.set_meta("gem", k == 4 and d.i % 3 == 0)
			loot.append(m)
	if host:
		host.queue_free()
	var pool: Array = W0.guests.filter(func(g): return (g in Lore.WOMEN) == women and not g in Lore.KIDS)
	if pool.is_empty():
		pool = ["m1"] if women else ["m2"]
	host = Hero3.new()
	add_child(host)
	host.setup(pool[d.i % pool.size()], person_mat())
	host.roam = true
	host.position = home_at + Vector3(1.5, 0, -1.5)
	host.heading = -PI / 2
	host.rotation.y = host.heading
	host_i = 0
	inside(true)
	orbit(1.0, true)
	aim_goal()
	feed_lamps()
	await Game.fade_to(0.0, 0.4)
	busy = false

func leave_house() -> void:
	busy = true
	hud.hint = ""
	Game.play("click", 0.6)
	await Game.fade_to(1.0, 0.3)
	room = ""
	pos = room_from
	vel = Vector3.ZERO
	cam_yaw = house_yaw
	hero.heading = cam_yaw - PI / 2
	hero.rotation.y = hero.heading
	inside(false)
	grass_at = Vector3.INF
	paint_t = 0
	orbit(1.0, true)
	await Game.fade_to(0.0, 0.4)
	busy = false
	aim_goal()
	remember()

func house_logic(use: bool, dt: float) -> void:
	var key := "Tap Use" if hud.touch else "Press E"
	var l := pos - home_at
	var tip := ""
	if host:
		var d := host.position.distance_to(pos)
		host.pose("idle")
		if d < 5:
			host.heading = atan2(-(pos.z - host.position.z), pos.x - host.position.x)
		host.apply(dt)
		if d < 1.9:
			tip = "%s to talk to %s" % [key, host_name]
			if use and not busy:
				use = false
				var lines := ["Come in, come in! Make yourself at home.", "I dropped some coins on the floor. Keep them if you find them!", gossip()]
				if not P.has("fed"):
					P.fed = []
				if not inside_name in P.fed and snacks < 5:
					P.fed.append(inside_name)
					snacks += 1
					Game.play("pickup", 0.9)
					hud.say("You must be hungry after all that walking! Here, take some food with you.  (+1 food)", 5.0, host_name)
				else:
					hud.say(lines[host_i % 3], 6.0, host_name)
				host_i += 1
	for q in loot.duplicate():
		if q.position.distance_to(pos + Vector3(0, 0.5, 0)) < 0.95:
			var gem: bool = q.get_meta("gem")
			burst(q.position, 10, Color(2, 1.6, 0.5) if not gem else Color(0.5, 1.6, 2.2), 2)
			earn(0 if gem else 3, 1 if gem else 0)
			Game.play("chime" if gem else "pickup", 1.3)
			loot.erase(q)
			q.queue_free()
	if l.z > 2.4 and absf(l.x) < 1.4 and tip == "":
		tip = "%s to go outside" % key
		if use and not busy:
			leave_house()
	hud.hint = tip if not busy else ""

## One furnished room, in the style of the country.
func build_home(v: int) -> void:
	var H: Dictionary = Lore.HOMES[id]
	var r := RandomNumberGenerator.new()
	r.seed = hash(id) + v * 31
	var O := HOUSES + Vector3(v * 48.0, 0, 0)
	var X := 4.8
	var Z := 4.0
	var Y := 3.1
	var bag := {}
	var put := func(a: Vector3, z: Vector3, tx: String, col: String, uv := 0.5, turn := 0.0) -> void:
		var k := tx + "|" + col
		if not bag.has(k):
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			bag[k] = st
		var st: SurfaceTool = bag[k]
		var B := Basis(Vector3.UP, turn)
		for f in [[Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 1, 0)], [Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(0, 1, 0)], [Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0)], [Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0)], [Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(0, 0, -1)], [Vector3(0, -1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1)]]:
			var h := z * 0.5
			var w := absf((f[1] as Vector3).dot(z))
			var t2 := absf((f[2] as Vector3).dot(z))
			for q in [[-1, -1], [1, 1], [1, -1], [-1, -1], [-1, 1], [1, 1]]:
				var c: Vector3 = f[0] * h + (f[1] as Vector3) * h * q[0] + (f[2] as Vector3) * h * q[1]
				st.set_normal(B * (f[0] as Vector3))
				st.set_uv(Vector2((q[0] * 0.5 + 0.5) * w * uv, (0.5 - q[1] * 0.5) * t2 * uv) + Vector2(a.x + a.z, a.y) * 0.13)
				st.set_uv2(Vector2.ZERO)
				st.add_vertex(O + a + B * c)
	var ball := func(a: Vector3, z: Vector3, tx: String, col: String) -> void:
		var k := tx + "|" + col
		if not bag.has(k):
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			bag[k] = st
		var st: SurfaceTool = bag[k]
		var sm := SphereMesh.new()
		sm.radius = 0.5
		sm.height = 1.0
		sm.radial_segments = 18
		sm.rings = 10
		var A := sm.get_mesh_arrays()
		var ib := Basis.from_scale(z)
		for i in A[Mesh.ARRAY_INDEX]:
			st.set_normal((ib.inverse() * (A[Mesh.ARRAY_NORMAL][i] as Vector3)).normalized())
			st.set_uv(A[Mesh.ARRAY_TEX_UV][i])
			st.set_uv2(Vector2.ZERO)
			st.add_vertex(O + a + ib * (A[Mesh.ARRAY_VERTEX][i] as Vector3))
	# the shell
	put.call(Vector3(0, -0.1, 0), Vector3(X * 2, 0.2, Z * 2), H.floor[0], H.floor[1], 0.45)
	put.call(Vector3(0, Y + 0.1, 0), Vector3(X * 2, 0.2, Z * 2), H.wood[0], H.wood[1], 0.4)
	put.call(Vector3(0, Y / 2, -Z - 0.1), Vector3(X * 2, Y, 0.2), H.wall[0], H.wall[1], 0.4)
	put.call(Vector3(0, Y / 2, Z + 0.1), Vector3(X * 2, Y, 0.2), H.wall[0], H.wall[1], 0.4)
	put.call(Vector3(-X - 0.1, Y / 2, 0), Vector3(0.2, Y, Z * 2), H.wall[0], H.wall[1], 0.4)
	put.call(Vector3(X + 0.1, Y / 2, 0), Vector3(0.2, Y, Z * 2), H.wall[0], H.wall[1], 0.4)
	for x in [-2.6, 0.0, 2.6]:
		put.call(Vector3(x, Y - 0.1, 0), Vector3(0.2, 0.2, Z * 2), "darkwood", "ffffff", 0.6)
	for q in [[Vector3(0, 0.07, -Z + 0.02), Vector3(X * 2, 0.14, 0.05)], [Vector3(-X + 0.02, 0.07, 0), Vector3(0.05, 0.14, Z * 2)], [Vector3(X - 0.02, 0.07, 0), Vector3(0.05, 0.14, Z * 2)]]:
		put.call(q[0], q[1], H.wood[0], H.wood[1], 0.6)
	# the door behind you
	put.call(Vector3(0, 1.05, Z - 0.02), Vector3(1.0, 2.1, 0.08), H.door, "ffffff", 0.7)
	for x in [-0.58, 0.58]:
		put.call(Vector3(x, 1.1, Z - 0.03), Vector3(0.14, 2.2, 0.12), "darkwood", "ffffff", 0.7)
	put.call(Vector3(0, 2.2, Z - 0.03), Vector3(1.3, 0.14, 0.12), "darkwood", "ffffff", 0.7)
	ball.call(Vector3(0.38, 1.0, Z - 0.09), Vector3(0.08, 0.08, 0.08), "", "d8b050")
	# windows with daylight behind them
	var wins := [[Vector3(-X + 0.01, 1.6, -0.6), PI / 2], [Vector3(-1.9 if v != 1 else 1.9, 1.65, -Z + 0.01), 0.0]]
	for w in wins:
		var g := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(1.3, 1.2)
		g.mesh = qm
		var gm := ShaderMaterial.new()
		gm.shader = shader("shader_type spatial;\nrender_mode unshaded, shadows_disabled;\nuniform sampler2D tex : source_color; void fragment(){ vec3 a = texture(tex, vec2(.2)+UV*.6).rgb; ALBEDO = a*1.35; }")
		gm.set_shader_parameter("tex", load("res://art2d/photo_%s.jpg" % id))
		g.material_override = gm
		g.position = O + w[0]
		g.rotation.y = w[1]
		add_child(g)
		var side := Vector3(cos(w[1]), 0, -sin(w[1]))
		var out := Vector3(sin(w[1]), 0, cos(w[1]))
		for q in [[side * 0.68, Vector3(0.10, 1.36, 0.10)], [side * -0.68, Vector3(0.10, 1.36, 0.10)], [Vector3(0, 0.64, 0), Vector3(1.46, 0.10, 0.10)], [Vector3(0, -0.64, 0), Vector3(1.6, 0.08, 0.22)], [Vector3.ZERO, Vector3(0.05, 1.24, 0.05)], [Vector3.ZERO, Vector3(1.3, 0.05, 0.05)]]:
			put.call(w[0] + q[0] + out * 0.04, q[1], "whitewood", "ffffff", 0.8, w[1])
		for sd in [-1.0, 1.0]:
			for k in 4:
				put.call(w[0] + side * sd * (0.66 + k * 0.085) + out * (0.11 + 0.03 * (k % 2)), Vector3(0.09, 1.7, 0.05), "", H.cloth[k % 2], 1.0, w[1])
		put.call(w[0] + Vector3(0, 0.90, 0) + out * 0.12, Vector3(2.2, 0.05, 0.05), "darkwood", "ffffff", 1.0, w[1])
		lamps.append({"p": O + w[0] + out * 0.9, "c": Color(0.82, 0.92, 1.0), "r": 5.2, "k": 1.15, "on": -1.0, "s": 0.0})
	# rug
	var rug := MeshInstance3D.new()
	var rp := PlaneMesh.new()
	rp.size = Vector2(3.0, 2.0)
	rug.mesh = rp
	var rm := ShaderMaterial.new()
	rm.shader = paint_shader
	keep(rm)
	rm.set_shader_parameter("tex", tex(H.rug))
	rug.material_override = rm
	rug.position = O + Vector3(-0.2, 0.012, 0.2)
	add_child(rug)
	var solid := func(a: Vector3, z: Vector3) -> void:
		add_solid("box", O.x + a.x, O.z + a.z, z.x / 2, z.z / 2, 0, O.y - 1, O.y + a.y + z.y / 2)
	# bed
	var bx := -X + 0.75 if v != 1 else X - 0.75
	var bz := -Z + 1.15
	put.call(Vector3(bx, 0.22, bz), Vector3(1.2, 0.30, 2.1), H.wood[0], H.wood[1], 0.7)
	put.call(Vector3(bx, 0.60, bz - 1.05), Vector3(1.25, 0.95, 0.10), "darkwood", "ffffff", 0.7)
	put.call(Vector3(bx, 0.46, bz + 0.02), Vector3(1.12, 0.22, 1.96), "plaster", "f6f2ea", 1.0)
	put.call(Vector3(bx, 0.52, bz + 0.34), Vector3(1.20, 0.18, 1.36), "", H.cloth[0], 1.0)
	put.call(Vector3(bx, 0.535, bz - 0.30), Vector3(1.21, 0.17, 0.16), "", H.cloth[1], 1.0)
	ball.call(Vector3(bx, 0.64, bz - 0.74), Vector3(0.84, 0.24, 0.42), "", "fbf8f0")
	solid.call(Vector3(bx, 0.4, bz), Vector3(1.3, 0.8, 2.2))
	# table and chairs
	var tb := Vector3(-0.6, 0, -1.5) if v == 0 else (Vector3(-1.9, 0, -1.2) if v == 1 else Vector3(-0.2, 0, -2.0))
	put.call(tb + Vector3(0, 0.74, 0), Vector3(1.25, 0.06, 0.8), H.wood[0], H.wood[1], 0.8)
	for x in [-0.54, 0.54]:
		for z in [-0.32, 0.32]:
			put.call(tb + Vector3(x, 0.37, z), Vector3(0.07, 0.74, 0.07), "darkwood", "ffffff", 1.0)
	solid.call(tb + Vector3(0, 0.4, 0), Vector3(1.25, 0.8, 0.8))
	for x in [-0.95, 0.95]:
		put.call(tb + Vector3(x, 0.44, 0), Vector3(0.42, 0.05, 0.42), "darkwood", "ffffff", 1.0)
		put.call(tb + Vector3(x * 1.2, 0.72, 0), Vector3(0.05, 0.55, 0.40), "darkwood", "ffffff", 1.0)
		for a in [-0.17, 0.17]:
			for c in [-0.17, 0.17]:
				put.call(tb + Vector3(x + a, 0.21, c), Vector3(0.05, 0.42, 0.05), "darkwood", "ffffff", 1.0)
		put.call(tb + Vector3(x, 0.48, 0), Vector3(0.36, 0.05, 0.36), "", H.cloth[1], 1.0)
	ball.call(tb + Vector3(-0.25, 0.83, 0.05), Vector3(0.36, 0.13, 0.36), "", "e9e2d2")
	for k in 5:
		ball.call(tb + Vector3(-0.25 + 0.09 * cos(k * 1.26), 0.91, 0.05 + 0.09 * sin(k * 1.26)), Vector3(0.11, 0.11, 0.11), "", ["c8402f", "e0902f", "d8b83a", "8aa83a", "b8402f"][k])
	ball.call(tb + Vector3(0.32, 0.84, -0.1), Vector3(0.15, 0.20, 0.15), "", H.cloth[0])
	put.call(tb + Vector3(0.12, 0.785, 0.22), Vector3(0.24, 0.03, 0.17), "", "7a3a2a", 1.0, 0.4)
	# shelf with books and jars
	var sx := X - 0.24 if v != 1 else -X + 0.24
	var sz := 0.6 if v != 1 else 1.4
	for y in [0.06, 0.62, 1.12, 1.62, 2.1]:
		put.call(Vector3(sx, y, sz), Vector3(0.40, 0.05, 1.5), H.wood[0], H.wood[1], 0.8)
	for z in [-0.75, 0.75]:
		put.call(Vector3(sx, 1.05, sz + z), Vector3(0.42, 2.1, 0.06), H.wood[0], H.wood[1], 0.8)
	for y in [0.09, 0.65, 1.15, 1.65]:
		var z := -0.66
		while z < 0.62:
			if r.randf() < 0.72:
				var w := r.randf_range(0.03, 0.07)
				var h := r.randf_range(0.24, 0.36)
				put.call(Vector3(sx, y + h / 2, sz + z + w / 2), Vector3(0.24, h, w), "", ["7a2f2a", "2f4a6a", "3f5a3a", "8a6a3a", "5a3a5a", "a88a5a", "c9b48a"][r.randi() % 7], 1.0)
				z += w + 0.004
			else:
				ball.call(Vector3(sx, y + 0.13, sz + z + 0.12), Vector3(0.2, 0.26, 0.2), "", ["b8764a", "4a7a86", "d8cba8", "7a4a34"][r.randi() % 4])
				z += 0.27
	solid.call(Vector3(sx, 1.0, sz), Vector3(0.5, 2.0, 1.6))
	# hearth or kitchen corner
	var hx := 2.5 if v != 1 else -0.2
	if H.fire:
		put.call(Vector3(hx, 0.75, -Z + 0.30), Vector3(1.7, 1.5, 0.6), H.stone, "ffffff", 0.7)
		put.call(Vector3(hx, 2.3, -Z + 0.22), Vector3(1.1, 1.7, 0.44), H.stone, "ffffff", 0.7)
		put.call(Vector3(hx, 1.53, -Z + 0.34), Vector3(1.95, 0.10, 0.74), "darkwood", "ffffff", 0.7)
		put.call(Vector3(hx, 0.50, -Z + 0.59), Vector3(0.95, 0.9, 0.04), "", "15100e", 1.0)
		for k in 3:
			put.call(Vector3(hx - 0.2 + k * 0.2, 0.14, -Z + 0.68), Vector3(0.6, 0.11, 0.11), "bark", "ffffff", 1.0, 0.5 - k * 0.5)
		for k in 5:
			var fl := thing("i_orb", O + Vector3(hx - 0.24 + k * 0.12, 0.28 + 0.07 * (k % 2), -Z + 0.68), 0.55)
			fl.scale = Vector3(0.35, 0.8 + 0.4 * (k % 2), 0.35)
			fl.material_override = flame_mat()
		lamps.append({"p": O + Vector3(hx, 0.7, -Z + 1.1), "c": Color(1, 0.52, 0.2), "r": 5.5, "k": 1.9, "on": -1.0, "s": randf() * 9})
	else:
		put.call(Vector3(hx, 0.45, -Z + 0.32), Vector3(2.0, 0.9, 0.62), H.stone, "ffffff", 0.7)
		put.call(Vector3(hx, 0.93, -Z + 0.33), Vector3(2.1, 0.06, 0.68), H.wood[0], H.wood[1], 0.8)
		for k in 4:
			ball.call(Vector3(hx - 0.75 + k * 0.45, 1.08, -Z + 0.3), Vector3(0.26, 0.24 + 0.08 * (k % 2), 0.26), "", ["a8603a", "3f6a7a", "c9b48a", "8a3a2a"][k])
		put.call(Vector3(hx, 1.75, -Z + 0.16), Vector3(1.8, 0.05, 0.30), H.wood[0], H.wood[1], 0.8)
		for k in 5:
			ball.call(Vector3(hx - 0.7 + k * 0.34, 1.90, -Z + 0.16), Vector3(0.17, 0.25, 0.17), "", ["d8cba8", "7a4a34", "4a7a56", "b8863a", "5a4a6a"][k])
	solid.call(Vector3(hx, 0.6, -Z + 0.35), Vector3(2.0, 1.2, 0.8))
	# pictures, plant, lamp
	for q in [[Vector3(0.5 if v != 1 else -2.9, 1.8, -Z + 0.03), "paintA"], [Vector3(-2.6 if v != 1 else 2.6, 1.8, Z - 0.03), "paintB"]]:
		put.call(q[0], Vector3(0.95, 0.70, 0.05), "", "8a6a34", 1.0)
		var pq := MeshInstance3D.new()
		var pm := QuadMesh.new()
		pm.size = Vector2(0.82, 0.57)
		pq.mesh = pm
		var pt := ShaderMaterial.new()
		pt.shader = paint_shader
		keep(pt)
		pt.set_shader_parameter("tex", tex(q[1]))
		pt.set_shader_parameter("bumpy", 0.0)
		pq.material_override = pt
		pq.position = O + q[0] + Vector3(0, 0, 0.03 if q[0].z < 0 else -0.03)
		pq.rotation.y = 0.0 if q[0].z < 0 else PI
		add_child(pq)
	var px := -X + 0.5 if v != 1 else X - 0.5
	ball.call(Vector3(px, 0.2, Z - 0.55), Vector3(0.46, 0.44, 0.46), "plaster", "b5653f")
	var lf := MeshInstance3D.new()
	lf.mesh = leaf_mesh([[0, 0.4, 0, 0.42], [0.12, 0.75, 0.05, 0.34], [-0.1, 0.65, -0.1, 0.30]], r, 7)
	lf.material_override = leafy("leaf_dark")
	lf.position = O + Vector3(px, 0.3, Z - 0.55)
	add_child(lf)
	add_solid("cyl", O.x + px, O.z + Z - 0.55, 0.3, 0, 0, O.y - 1, O.y + 1)
	put.call(Vector3(0, Y - 0.35, -0.2), Vector3(0.02, 0.5, 0.02), "", "2a2420", 1.0)
	ball.call(Vector3(0, Y - 0.68, -0.2), Vector3(0.34, 0.30, 0.34), "", "ffe9b8")
	lamps.append({"p": O + Vector3(0, Y - 0.85, -0.2), "c": Color(1, 0.78, 0.48), "r": 6.5, "k": 1.25, "on": -1.0, "s": 0.0})
	for k in bag:
		var st: SurfaceTool = bag[k]
		var a: PackedStringArray = k.split("|")
		var m := ShaderMaterial.new()
		m.shader = paint_shader
		keep(m)
		m.set_shader_parameter("tex", tex(a[0]) if a[0] != "" else white_tex())
		m.set_shader_parameter("tint", Color(a[1]))
		if a[1] == "ffe9b8":
			m.set_shader_parameter("lit", 1.4)
		var mi := MeshInstance3D.new()
		mi.mesh = st.commit()
		mi.material_override = m
		add_child(mi)
	# walls to bump into and a floor to stand on
	for q in [[0, -Z - 0.5, X + 1, 0.5], [0, Z + 0.5, X + 1, 0.5], [-X - 0.5, 0, 0.5, Z + 1], [X + 0.5, 0, 0.5, Z + 1]]:
		add_solid("box", O.x + q[0], O.z + q[1], q[2], q[3], 0, O.y - 3, O.y + 6)
	var e := [Vector2(O.x, O.z), X + 1, Z + 1, 0.0, O.y, O.y]
	for i in range(int(floor((O.x - 6) / 12)), int(floor((O.x + 6) / 12)) + 1):
		for j in range(-1, 1):
			var kk := Vector2i(i, j)
			if not plats.has(kk):
				plats[kk] = []
			plats[kk].append(e)

func white_tex() -> Texture2D:
	return ImageTexture.create_from_image(Image.create_from_data(1, 1, false, Image.FORMAT_RGB8, PackedByteArray([255, 255, 255])))

# ------------------------------------------------------------ what to do: the little list and the help box

func list_todo() -> void:
	var l := []
	if room == "hall":
		hud.todo = halls.todo()
		return
	if room == "delve":
		hud.todo = delve.todo_rows()
		return
	if boss_on or finds.is_empty():
		hud.todo = []
		return
	if not is_night:
		for f in finds:
			if f.slot < 3:
				l.append([hud.icon(item_name(f.id)), f.name, have(f.id)])
		var helped := guides.filter(func(q): return q.g.type != "stone" and (q.f.told or have(q.f.id))).size()
		l.append([hud.icon("i_teddy"), "Help people  %d / %d" % [helped, guides.filter(func(q): return q.g.type != "stone").size()], helped >= 3])
		l.append([hud.icon("w_" + Lore.WEAPONS[id][0]), "Weapons  %d" % weapons_here().size(), weapons_here().size() >= 2])
		l.append([hud.icon("r_" + id), "Lost power", delve.has("relic")])
		var ns := lodes.filter(func(q): return not q.n).size()
		l.append([hud.icon("i_crystal"), "Hidden stones  %d / %d" % [ns, lodes.size()], ns == lodes.size()])
		l.append([hud.icon("i_nightlight"), "Sleep", false])
	else:
		for q in trials:
			l.append([hud.icon({"seal": "i_crystal", "fires": "i_torch", "collect": "i_mapbit", "order": "i_orb"}[q.kind]), q.name + ("  %d / %d" % [q.got, q.bits.size()] if q.kind in ["fires", "collect"] and not q.done else ""), q.done])
		l.append([hud.icon("r_" + id), "Lost power", delve.has("relic")])
		l.append([hud.icon("i_nightlight"), Lore.BOSS[W0.boss].name.capitalize(), false])
	hud.todo = l

func open_help() -> void:
	var rows := []
	if not is_night:
		var pics := []
		var names := []
		for f in finds:
			if f.slot < 3:
				pics.append([hud.icon(item_name(f.id)), have(f.id)])
				names.append(f.name)
		var helped := guides.filter(func(q): return q.g.type != "stone" and (q.f.told or have(q.f.id))).size()
		rows.append({"pics": pics, "head": "Find 3 souvenirs", "lines": ["%s." % ", ".join(PackedStringArray(names)), "Walk with W A S D or the arrow keys. Look around with the mouse.", "They shine. Go close and press E."], "done": found_count() == 3})
		rows.append({"pics": [[hud.icon("i_teddy"), false]], "head": "Help 3 people", "lines": ["Look for \"Needs your help\" under a name. Press E to talk.", "Do the small job they ask for.", "They will take you to one hidden souvenir."], "done": helped >= 3})
		rows.append({"pics": [[hud.icon("i_scroll"), false]], "head": "Read the carved stones", "lines": ["Old stones give you clues. Press E to read one.", "Your diary keeps every clue. Press Tab to open it."], "done": false})
		rows.append({"pics": [[hud.icon("w_" + Lore.WEAPONS[id][0]), have(Lore.WEAPONS[id][0])], [hud.icon("i_coin"), false], [hud.icon("i_gemc"), false]], "head": "Collect extra things", "lines": ["A weapon makes the night easier.", "Coins buy tickets. Gems buy friends and upgrades.", "Open house doors too. There are coins and food inside.", "Watch your food bar. Press F to eat."], "done": weapons_here().size() >= 2})
		rows.append({"pics": [[hud.icon("r_" + id), delve.has("relic")], [hud.icon("i_crystal"), false]], "head": "Find the lost power", "lines": [("Go inside %s. Solve the riddle, then climb down the stairs." if halls and halls.joined else "Go inside %s. The door glows.") % delve.door[4], "Beat the guardian and take the power. Press R to use it.", "You need it to win against the boss!", "Shining stones hide far from the roads. They make you stronger for ever."], "done": delve.has("relic")})
		rows.append({"pics": [[hud.icon("i_nightlight"), false]], "head": "Go to bed", "lines": ["First have all 3 souvenirs.", "Then go to %s and press E at the bed." % W0.bed[2], "The night begins!"], "done": false})
	else:
		for q in trials:
			rows.append({"pics": [[hud.icon({"seal": "i_crystal", "fires": "i_torch", "collect": "i_mapbit", "order": "i_orb"}[q.kind]), q.done]], "head": q.name, "lines": {"seal": ["Beat the big guardian first.", "Then stand at the glowing stone.", "Hold E until it breaks."], "fires": ["Find every fire bowl.", "Stand next to it.", "Hold E until it burns."], "collect": ["Find all the shining pieces and walk over them.", "Bring them to the stone table.", "Press E there."], "order": ["Watch which stones light up.", "Step on them in the same order.", "Do it 3 times."]}[q.kind], "done": q.done})
		rows.append({"pics": [[hud.icon("r_" + id), delve.has("relic")], [hud.icon("i_crystal"), false]], "head": "Find the lost power", "lines": [("Go inside %s. Solve the riddle, then climb down the stairs." if halls and halls.joined else "Go inside %s. The door glows.") % delve.door[4], "Beat the guardian and take the power. Press R to use it.", "You need it to win against the boss!", "Shining stones hide far from the roads. They make you stronger for ever."], "done": delve.has("relic")})
		var pw: Array = Lore.POWERS[id]
		rows.append({"pics": [[hud.icon("i_" + pw[0].item), false], [hud.icon("i_" + pw[1].item), false], [hud.icon("i_" + pw[2].item), false]], "head": "Face %s" % Lore.BOSS[W0.boss].name.capitalize(), "lines": ["The way opens after all 3 jobs.", "Keys 1, 2 and 3 use your souvenirs. The right one breaks the armour.", "At the end its heart hides. Only the lost power (R) can break it!"], "done": false})
		rows.append({"pics": [[hud.icon("i_teddy"), false]], "head": "Stay safe", "lines": ["Left click hits. Right click blocks.", "C rolls away. Q changes your weapon.", "R uses your lost power. T changes it.", "F eats food. It fills your food bar and gives health back."], "done": false})
	await hud.steps("What to do today" if not is_night else "What to do tonight", rows)

# ------------------------------------------------------------ sleep

func fall_asleep() -> void:
	busy = true
	finishing = true
	hud.goal = ""
	hud.hint = ""
	hud.bars_goal = 1
	extra_cam = pos + Vector3(sin(cam_yaw), 0, cos(cam_yaw)) * -16 + Vector3(0, 8, 0)
	look_at_ = pos + Vector3(0, 3, 0)
	hud.say(Lore.SLEEP[id], 4.0)
	tod_goal = 1.0
	while tod < 0.985:
		await get_tree().process_frame
	Game.play("chime", 0.6)
	hud.title("MIDNIGHT", "The souvenirs awaken. So does everything else.", 3.4)
	posing = true
	var a := t
	Game.play("magic")
	while t - a < 3.4:
		hero.pose("float")
		hero.power = sin(PI * clampf((t - a) / 3.4, 0, 1)) * 1.3
		ending = smoothstep(0, 3.4, t - a)
		sea.set_shader_parameter("shock", Vector3(pos.x, pos.z, (t - a) * 60))
		await get_tree().process_frame
	hero.power = 0
	posing = false
	extra_cam = Vector3.ZERO
	hud.bars_goal = 0
	finishing = false
	P.stage = 1
	Game.save_game()
	wake_night()
	busy = false
	taken = taken.duplicate()
	remember()
	hud.say(Lore.NIGHT[id], 6.0)
	show_help = not quiet

var shut_cells := []
## The boss arena is closed until the trials are done, so roads and guide lights go round it.
func close_arena(on: bool) -> void:
	for c in shut_cells:
		nav.set_point_solid(c, false)
	shut_cells.clear()
	if not on:
		return
	var A := Vector2(W0.arena[0], W0.arena[1])
	var r: float = W0.arena[2] + 1.5
	for j in range(int((A.y - r + half) / 2), int((A.y + r + half) / 2) + 1):
		for i in range(int((A.x - r + half) / 2), int((A.x + r + half) / 2) + 1):
			var c := Vector2i(i, j)
			if nav.is_in_boundsv(c) and nav.get_point_position(c).distance_to(A) < r and not nav.is_point_solid(c):
				nav.set_point_solid(c)
				shut_cells.append(c)

func wake_night() -> void:
	is_night = true
	close_arena(trials_left() > 0)
	tod = 1.0
	tod_goal = 1.0
	ending = 1.0
	checkpoint = pos
	hp = max_hp()
	snacks = 3
	food = 100.0
	stamina = 100
	energy = 100
	errand = {}
	escort = {}
	follow = false
	best_weapon()
	aim_goal()

# ------------------------------------------------------------ night: three trials

func set_trials() -> void:
	for i in W0.trials.size():
		var q: Dictionary = W0.trials[i].duplicate(true)
		q.i = i
		q.done = i in P.trials
		q.p = Vector3(q.at[0], top(Vector3(q.at[0], hgt(q.at[0], q.at[1]) + 2, q.at[1])), q.at[1])
		q.k = 0.0
		q.seen = false
		q.bits = []
		q.got = 0
		match q.kind:
			"fires":
				for s in q.spots:
					var p := Vector3(s[0], top(Vector3(s[0], hgt(s[0], s[1]) + 2, s[1])), s[1])
					q.bits.append({"p": p, "n": thing("brazier", p, 1.25), "fire": null, "k": 0.0, "lit": q.done})
			"collect":
				var al := thing("altar", q.p, 1.1)
				al.name = "altar%d" % i
				for s in q.spots:
					var p := Vector3(s[0], top(Vector3(s[0], hgt(s[0], s[1]) + 2, s[1])), s[1])
					var m := thing("i_mapbit", p + Vector3(0, 1.1, 0), 2.0)
					m.visible = false
					if id in ["maldives", "brazil"]:
						paper(m)
					shine(m, Color("ffe08a"), 0.9 if not id in ["maldives", "brazil"] else 0.7)
					q.bits.append({"p": p, "n": m, "lit": q.done})
			"order":
				q.seq = []
				q.play = -1.0
				q.round = 0
				q.step = 0
				for k in 4:
					var a := k * PI / 2 + PI / 4
					var p: Vector3 = q.p + Vector3(cos(a), 0, sin(a)) * 3.6
					p.y = top(p + Vector3(0, 1, 0))
					var m := MeshInstance3D.new()
					var cy := CylinderMesh.new()
					cy.top_radius = 1.15
					cy.bottom_radius = 1.3
					cy.height = 0.34
					cy.radial_segments = 8
					m.mesh = cy
					var sm := StandardMaterial3D.new()
					sm.albedo_color = [Color("4fc3f7"), Color("ff8a65"), Color("aed581"), Color("ce93d8")][k]
					sm.emission_enabled = true
					sm.emission = sm.albedo_color
					sm.emission_energy_multiplier = 0.1
					sm.roughness = 0.8
					m.material_override = sm
					m.position = p + Vector3(0, 0.08, 0)
					add_child(m)
					q.bits.append({"p": p, "n": m, "lit": false, "glow": 0.0, "on": false})
		trials.append(q)

func trials_left() -> int:
	var k := 0
	for q in trials:
		k += int(not q.done)
	return k

func finish_trial(q: Dictionary) -> void:
	q.done = true
	P.trials.append(q.i)
	checkpoint = pos
	hp = max_hp()
	snacks = 3
	hero.power = 0
	Game.play("thunder")
	Game.play("win")
	hud.flash = 0.8
	shake = 1.2
	burst(q.p + Vector3(0, 2.0, 0), 50, Color(0.4, 1.7, 2), 9)
	shock_at = [q.p.x, q.p.z, 0.0]
	spill(q.p, 12, 1)
	Game.save_game()
	hud.title("TRIAL COMPLETE", "%s     Health restored" % q.name, 3.0)
	aim_goal()
	if trials_left() == 0:
		close_arena(false)
		P.stage = 2
		Game.save_game()
		await get_tree().create_timer(3.2).timeout
		hud.title("LEVEL %d" % (Lore.ORDER.find(id) * 3 + 3), "%s is waiting" % Lore.BOSS[W0.boss].name.capitalize(), 3.0)

func ambush(p: Vector3, k: int, kinds := ["mob", "fast", "fly"]) -> void:
	var made := 0
	if room == "delve":
		for i in k:
			var q: Vector3 = delve.near_free(p, 3.5, 8.0)
			if q != Vector3.INF:
				var f := make_foe(kinds.pick_random(), q)
				f.p = q
				f.home = q
				f.to = q
				f.where = "delve"
				f.seen = true
				f.cd = 1.0
				f.extra = true
				foes.append(f)
				burst(q + Vector3(0, 0.6, 0), 14, Color(0.7, 0.4, 2), 3)
		return
	k += Lore.ORDER.find(id) / 4
	for i in 12:
		if made >= k:
			return
		var a := randf() * TAU
		var q := p + Vector3(cos(a), 0, sin(a)) * randf_range(5, 8)
		if hgt(q.x, q.z) > 0.3 and absf(hgt(q.x, q.z) - p.y) < 3 and push(q, 0.5).distance_to(q) < 0.1:
			var f := make_foe(kinds.pick_random(), q)
			f.seen = true
			f.cd = 1.0
			f.extra = true
			foes.append(f)
			burst(q + Vector3(0, 0.6, 0), 14, Color(0.7, 0.4, 2), 3)
			made += 1

func night_logic(use: bool, dt: float) -> void:
	ending = 1.0
	if busy or boss_on:
		return
	var tip := ""
	var key := "Hold Use" if hud.touch else "Hold E"
	var tapk := "Tap Use" if hud.touch else "Press E"
	var hold_e := down(KEY_E, "use")
	for q in trials:
		if q.done:
			continue
		var d := Vector2(pos.x - q.p.x, pos.z - q.p.z).length()
		if d < 24 and not q.seen:
			q.seen = true
			hud.title(q.name.to_upper(), q.get("text", "Defeat the guardian, then break the seal."), 4.2)
		match q.kind:
			"seal":
				if d < 3.4:
					var alive := false
					for f in foes:
						if f.big and not f.dead and f.home.distance_to(q.p) < 14:
							alive = true
					if alive:
						tip = "Defeat the guardian first"
					else:
						tip = "%s to break the seal" % key
						q.k = q.k + dt / 2.6 if hold_e else maxf(0, q.k - dt)
						hero.power = q.k
						if hold_e and fmod(t, 0.1) < dt:
							burst(q.p + Vector3(0, 2.3, 0), 2, Color(0.4, 1.7, 2), 3)
						if q.k >= 1:
							finish_trial(q)
			"fires":
				for b in q.bits:
					if b.lit:
						continue
					if b.p.distance_to(pos) < 2.8:
						tip = "%s to light it" % key
						b.k = b.k + dt / 1.1 if hold_e else maxf(0, b.k - dt)
						if b.k >= 1:
							light_fire(b)
							q.got += 1
							Game.play("magic", 1.2)
							burst(b.p + Vector3(0, 1.8, 0), 30, Color(2.2, 1.2, 0.4), 4)
							ambush(b.p, 3)
							hud.say("Lit %d of %d" % [q.got, q.bits.size()], 2.0)
							if q.got >= q.bits.size():
								finish_trial(q)
			"collect":
				for b in q.bits:
					b.n.visible = not b.lit
					if b.lit:
						continue
					b.n.rotation.y += dt * 1.4
					if b.p.distance_to(pos) < 2.0:
						b.lit = true
						q.got += 1
						Game.play("chime", 1 + q.got * 0.1)
						burst(b.n.position, 24, Color(2, 1.8, 0.8), 4)
						hud.say("Piece %d of %d" % [q.got, q.bits.size()] + ("     Bring them together at %s" % q.name if q.got >= q.bits.size() else ""), 3.4)
						ambush(b.p, 3)
				if q.got < q.bits.size() and d < 3.4 and tip == "":
					tip = "This table waits for %d pieces. You have %d. They shine in the dark, far apart." % [q.bits.size(), q.got]
				if q.got >= q.bits.size() and d < 3.4:
					tip = "%s to put the pieces together" % tapk
					if use:
						use = false
						finish_trial(q)
			"order":
				if d < 14:
					order_game(q, dt)
	var A := Vector2(W0.arena[0], W0.arena[1])
	var ad := A.distance_to(Vector2(pos.x, pos.z))
	if trials_left() > 0:
		if ad < W0.arena[2] and ad > 0.1:
			var o: Vector2 = (Vector2(pos.x, pos.z) - A).normalized() * float(W0.arena[2])
			pos.x = A.x + o.x
			pos.z = A.y + o.y
			tip = "A wall of light. It opens when all 3 trials are done."
	elif ad < W0.arena[2] * 0.62 and not delve.has("relic"):
		tip = "Its heart cannot be hurt yet. Find the lost power inside %s first." % delve.door[4]
	elif ad < W0.arena[2] * 0.62:
		tip = "%s to face %s" % [tapk, Lore.BOSS[W0.boss].name.capitalize()]
		if use:
			start_boss()
	if room == "" and tip == "" and not busy and at_hall():
		tip = "%s to go inside" % tapk
		if use:
			use = false
			halls.enter()
	elif room == "" and tip == "" and P.secret and at_back_door():
		tip = "%s to use the secret way" % tapk
		if use:
			use = false
			enter_room(true)
	elif room == "" and tip == "" and Vector2(W0.secret.enter[0], W0.secret.enter[1]).distance_to(Vector2(pos.x, pos.z)) < 3.2:
		tip = "%s to step through" % tapk
		if use:
			enter_room()
	if room == "" and tip == "" and not busy:
		tip = shut_door()
	hud.hint = tip

func light_fire(b: Dictionary) -> void:
	b.lit = true
	b.fire = thing("i_orb", b.p + Vector3(0, 1.9, 0), 1.4)
	lamps.append({"p": b.p + Vector3(0, 2.2, 0), "c": Color(1, 0.6, 0.25), "r": 13.0, "k": 2.2, "on": -1.0, "s": randf() * 9})
	b.fire.material_override = flame_mat()

func flame_mat() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(2.2, 1.2, 0.4)
	return m

## Four stones light up in turn; step on them in the same order. Three rounds.
func order_game(q: Dictionary, dt: float) -> void:
	if q.seq.is_empty():
		for i in 5:
			q.seq.append(rng.randi() % 4 if i == 0 else (int(q.seq[i - 1]) + 1 + rng.randi() % 3) % 4)
		q.play = -1.2
	var count: int = 3 + q.round
	for b in q.bits:
		b.glow = maxf(0, b.glow - dt * 2.2)
		b.n.material_override.emission_energy_multiplier = 0.12 + 2.4 * b.glow
	if q.play < count * 0.7:
		var was: float = q.play
		q.play += dt
		var i := int(floor(q.play / 0.7))
		if q.play >= 0 and i < count and int(floor(was / 0.7)) != i:
			q.bits[q.seq[i]].glow = 1.0
			Game.play("chime", [0.8, 1.0, 1.2, 1.5][q.seq[i]])
		for b in q.bits:
			b.on = b.p.distance_to(pos) < 1.25
		return
	for k in 4:
		var b: Dictionary = q.bits[k]
		var on: bool = Vector2(b.p.x - pos.x, b.p.z - pos.z).length() < 1.15 and on_ground
		if on and not b.on:
			b.glow = 1.0
			Game.play("chime", [0.8, 1.0, 1.2, 1.5][k])
			if k == int(q.seq[q.step]):
				q.step += 1
				if q.step >= count:
					q.step = 0
					q.round += 1
					if q.round >= 3:
						finish_trial(q)
						return
					q.play = -1.4
					hud.say("Yes! One stone more now. Watch.", 2.4)
			else:
				q.step = 0
				q.play = -1.8
				Game.play("hurt", 1.4)
				hud.say("Not quite. Step off and watch the stones again.", 2.6)
				ambush(q.p, 1)
		b.on = on

# ------------------------------------------------------------ monsters

func make_foe(kind: String, at: Vector3) -> Dictionary:
	var model: String = Lore.MOBS[id].get(kind, Lore.MOBS[id].mob)
	var S: Dictionary = Lore.STATS[model]
	var ix: int = Lore.ORDER.find(id)
	var grow_ := 1.24 + 0.24 * ix
	at.y = top(Vector3(at.x, hgt(at.x, at.z) + 4, at.z)) if room != "delve" else at.y
	var f := {"n": null, "kind": kind, "model": model, "S": S, "home": at, "p": at, "hp": S.hp * grow_, "max": S.hp * grow_, "big": kind == "big", "mode": "idle", "t": randf() * 3, "to": at, "stun": 0.0, "root": 0.0, "cd": 0.0, "hit": false, "dead": false, "seen": false, "flash": 0.0, "combo": 0, "extra": false, "dir": Vector3.ZERO, "burn": 0.0, "dmg": S.dmg * ((1.15 + 0.11 * ix) if kind == "big" else (1.4 + 0.20 * ix)),
		"pows": [], "where": "", "grow": 1.0, "shell": 0, "pw_t": randf_range(2.0, 5.0), "marked": 0.0, "ice": 0.0, "kids": 0, "path": PackedVector2Array(), "path_t": 0.0}
	bless(f, ix)
	return f

## Some monsters have a power of their own. Later places have more of them, and more kinds.
func bless(f: Dictionary, ix: int) -> void:
	if f.kind == "swarm":
		return
	var h := absi(hash("%s%d%d%s" % [id, int(f.p.x * 3), int(f.p.z * 3), f.kind]))
	var chance: float = [0.16, 0.24, 0.30, 0.36, 0.42, 0.47, 0.52, 0.57, 0.62, 0.68][ix]
	if h % 1000 >= chance * 1000:
		return
	# the newest power is the most common one
	var n2: int = ix if (h / 1000) % 100 < 45 else (h / 7000) % (ix + 1)
	f.pows = [Lore.FOE_ORDER[n2]]
	if ix >= 7 and (h / 90000) % 100 < 35 + (ix - 7) * 15:
		var m2: int = (n2 + 1 + (h / 500000) % ix) % (ix + 1)
		if m2 != n2:
			f.pows.append(Lore.FOE_ORDER[m2])
	f.max *= 1.2
	f.hp = f.max
	f.grow = 1.1
	if "shell" in f.pows:
		f.shell = 3

func body_for(f: Dictionary) -> Node3D:
	var b: Node3D = Beast.new() if Beast.book.has(f.model) or f.S.rig == "beast" else Hero3.new()
	add_child(b)
	if not f.has("mat"):
		f.mat = person_mat()
	b.setup(f.model, f.mat)
	b.roam = true
	b.scale = Vector3.ONE * f.S.size * f.grow
	if f.S.get("held", "") != "" and kit_mesh.has("w_" + f.S.held):
		b.hold(kit_mesh["w_" + f.S.held])
	b.position = f.p
	if f.pows.size() > 0:
		var c := Color(Lore.FOE_POWERS[f.pows[0]][2])
		if f.shell > 0:
			var o := MeshInstance3D.new()
			var sm := SphereMesh.new()
			sm.radius = 1.0
			sm.height = 2.0
			sm.radial_segments = 20
			sm.rings = 10
			o.mesh = sm
			var q := ShaderMaterial.new()
			q.shader = shader("shader_type spatial;\nrender_mode unshaded, blend_add, depth_draw_never, shadows_disabled;\nuniform vec3 c:source_color; uniform float k=1.;\nvoid fragment(){ float r=1.-abs(dot(NORMAL,VIEW)); ALBEDO=c*(pow(r,4.)*.75+.05)*k*(.85+.15*sin(TIME*4.)); }")
			q.set_shader_parameter("c", c)
			o.material_override = q
			o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			o.position = Vector3(0, 0.95 * f.S.tall, 0)
			o.scale = Vector3(0.80, 1.05 * f.S.tall, 0.80)
			b.add_child(o)
			b.set_meta("bubble", o)
		# a pool of coloured light under its feet tells you which power it has
		var d := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(3.0, 3.0)
		qm.orientation = PlaneMesh.FACE_Y
		d.mesh = qm
		var dm := ShaderMaterial.new()
		dm.shader = shader("shader_type spatial;\nrender_mode unshaded, blend_add, depth_draw_never, shadows_disabled;\nuniform vec3 c:source_color; uniform float k=1.;\nvoid fragment(){ vec2 p=UV*2.-1.; float r=length(p); float a=atan(p.y,p.x); float s=.6+.4*sin(a*5.+TIME*3.); ALBEDO=c*(smoothstep(1.,.2,r)*.35+smoothstep(.10,.0,abs(r-.72))*s)*k; }")
		dm.set_shader_parameter("c", c)
		d.material_override = dm
		d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		d.position = Vector3(0, 0.05, 0)
		b.add_child(d)
		b.set_meta("halo", dm)
	return b

func aim_at() -> Vector3:
	return decoy.p if not decoy.is_empty() else pos

func nearest(r: float):
	var best = null
	for f in foes:
		if f.dead or not f.n:
			continue
		var d: float = f.p.distance_to(pos)
		if d < r:
			r = d
			best = f
	if boss_on and boss and boss.alive():
		if boss.near(pos) < r:
			best = boss.as_foe
	return best

func strike(d: float) -> void:
	var fw := Vector3(cos(hero.heading), 0, -sin(hero.heading))
	for f in foes:
		if f.dead or not f.n or f in hitlist:
			continue
		var v: Vector3 = f.p - pos
		var reach: float = (2.7 if f.big else 2.25) + arm.reach
		if absf(v.y) < 2.2 and Vector2(v.x, v.z).length() < reach and Vector3(v.x, 0, v.z).normalized().dot(fw) > 0.2:
			hitlist.append(f)
			harm(f, d * (2.0 if f.stun > 0 or f.ice > 0 else 1.0), "heavy" if act == "a3" else "")
			if fury_t > 0:
				hp = minf(max_hp(), hp + 4)
	if room == "delve":
		if not "wall" in hitlist:
			hitlist.append("wall")
			delve.strike(pos + fw * 1.1)
	if boss_on and boss and boss.alive() and not boss in hitlist and boss.near(pos) < 1.5 + arm.reach:
		hitlist.append(boss)
		boss.hit(d)
	if act == "a3" and arm.special == "nova" and not "nova" in hitlist:
		hitlist.append("nova")
		var at := pos + fw * 1.8
		burst(at + Vector3(0, 0.8, 0), 26, Color(arm.color) * 1.8, 6)
		Game.play("magic", 1.5)
		for f in foes:
			if not f.dead and f.n and f.p.distance_to(at) < 3.6 and not f in hitlist:
				harm(f, d * 0.6, "magic")

func harm(f: Dictionary, d: float, how := "") -> void:
	if f.dead:
		return
	if f.shell > 0:
		f.shell = 0 if how == "magic" else f.shell - 1
		f.flash = 0.14
		f.seen = true
		Game.play("pulse", 1.5)
		burst(f.p + Vector3(0, 1.1, 0), 12, Color(2.0, 1.7, 0.7), 4)
		if f.shell <= 0:
			f.stun = maxf(f.stun, 1.2)
			Game.play("shutter", 0.8)
		return
	if "stone" in f.pows and how == "" and f.stun <= 0 and f.ice <= 0:
		d *= 0.25 if not f.get("boss", false) else 0.5
		Game.play("shutter", 1.7)
	if f.marked > 0:
		d *= 1.6
	f.hp -= d
	f.flash = 0.14
	f.seen = true
	freeze_t = 0.05
	shake = maxf(shake, 0.25)
	Game.play("thud", randf_range(1.0, 1.3))
	burst(f.p + Vector3(0, 1.1, 0), 9, Color(look.get("spark", "7fffe0")) * 1.6, 4)
	pop_number(f.p + Vector3(0, 1.7 * f.S.size, 0), d)
	var v: Vector3 = (f.p - pos)
	v.y = 0
	f.p = push(f.p + v.normalized() * (0.12 if f.big else 0.3), 0.4)
	if f.mode == "wind" and not f.big and randf() < 0.32 - 0.03 * Lore.ORDER.find(id):
		f.mode = "chase"
		f.cd = 0.5
	if f.hp <= 0:
		f.dead = true
		f.t = 0
		if f.has("id") and f.where == "delve" and not f.id in delve.done.dead:
			delve.done.dead.append(f.id)
		if "split" in f.pows and not f.get("boss", false):
			for k in 2:
				var q := push(f.p + Vector3(1.1 if k else -1.1, 0, 0.4), 0.4)
				var c := make_foe("swarm", q)
				c.p = q
				c.home = q
				c.where = f.where
				c.extra = true
				c.seen = true
				c.cd = 0.8
				foes.append(c)
		energy = minf(100, energy + 14)
		hp = minf(max_hp(), hp + (35 if f.big else 6))
		Game.play("magic", 1.4)
		burst(f.p + Vector3(0, 1.2, 0), 26, Color(look.get("spark", "7fffe0")) * 1.8, 6)
		spill(f.p, 14 if f.big else (1 if f.kind == "swarm" else 3), 2 if f.big else int(randf() < (0.16 if f.pows.is_empty() else 0.45)))

var numbers := []
func pop_number(p: Vector3, d: float) -> void:
	numbers.append([p + Vector3(randf_range(-0.3, 0.3), 0, 0), str(int(round(d))), 0.0])

func fall_down() -> void:
	busy = true
	hp = 0
	fallen += 1
	act = ""
	posing = true
	hero.pose("down")
	hero.spin = -1.4
	hud.title("DEFEATED", Lore.TIPS.pick_random(), 3.0)
	await get_tree().create_timer(2.4).timeout
	await Game.fade_to(1.0, 0.5)
	hero.spin = 0
	posing = false
	shots.clear()
	for m in marks:
		m.n.hide()
		m.t = -1.0
	if boss_on:
		end_boss_fight(false)
	pos = checkpoint
	vel = Vector3.ZERO
	hp = max_hp()
	chill_t = 0
	venom_t = 0
	fury_t = 0
	if room == "delve":
		delve.calm(true)
	snacks = maxi(snacks, 3)
	food = maxf(food, 60.0)
	stamina = 100
	energy = maxf(energy, 70)
	for i in range(foes.size() - 1, -1, -1):
		var f: Dictionary = foes[i]
		if f.extra:
			if f.n:
				f.n.queue_free()
			foes.remove_at(i)
		elif not f.dead and f.where == "":
			f.p = f.home
			f.hp = f.max
			f.shell = 3 if "shell" in f.pows else 0
			f.mode = "idle"
			f.seen = false
	orbit(1.0, true)
	await Game.fade_to(0.0, 0.6)
	busy = false
	aim_goal()

func think(dt: float) -> void:
	danger = move_toward(danger, 1.0 if boss_on else 0.0, dt * 0.5)
	var me := aim_at()
	var pace := 0.35 if slow_t > 0 else 1.0
	var attackers := 0
	var most: int = [2, 2, 3, 3, 3, 3, 4, 4, 4, 5][Lore.ORDER.find(id)]
	var inn := room == "delve"
	for f in foes:
		if f.mode in ["wind", "hit"]:
			attackers += 1
	for f in foes:
		var d: float = f.p.distance_to(me)
		if not fighting() or (f.where == "delve") != inn or f.p.distance_to(pos) > (64 if not inn else 40) or room not in ["", "delve"] or (f.dead and f.t > 1.6):
			if f.n:
				f.n.queue_free()
				f.n = null
			continue
		if not f.n:
			f.n = body_for(f)
		var S: Dictionary = f.S
		var quick: float = (1.3 if "swift" in f.pows else 1.0) * (1.35 if "rage" in f.pows and f.hp < f.max * 0.5 else 1.0)
		f.marked = maxf(0, f.marked - dt)
		f.ice = maxf(0, f.ice - dt)
		f.t += dt * (1.0 if f.dead else pace)
		f.stun = maxf(0, f.stun - dt)
		f.root = maxf(0, f.root - dt)
		f.cd = maxf(0, f.cd - dt * pace * quick)
		f.flash = maxf(0, f.flash - dt)
		if f.burn > 0:
			f.burn -= dt
			if fmod(f.burn, 0.5) < dt and not f.dead:
				harm(f, 5, "magic")
		var body: Node3D = f.n
		var go := Vector3.ZERO
		var spd := 0.0
		var em: StandardMaterial3D = body.get_meta("eye")
		var calm := Color(S.eye)
		if f.dead:
			body.pose("down")
			body.spin = 1.5 * smoothstep(0, 0.4, f.t)
			body.position = f.p - Vector3(0, 1.3 * S.size * smoothstep(0.6, 1.6, f.t), 0)
			body.apply(dt)
			continue
		var to: Vector3 = me - f.p
		to.y = 0
		if not f.seen:
			var fw := Vector3(cos(body.rotation.y), 0, -sin(body.rotation.y))
			var sight := 21.0 if to.normalized().dot(fw) > 0.2 else 7.5
			if hero.speed < 3 and d > 4:
				sight *= 0.6
			if d < sight and not busy and (not inn or delve.clear(f.p, me)):
				f.seen = true
				f.cd = randf_range(0.3, 0.9)
				Game.play("roar", 1.7 if not f.big else 1.0)
				teach(f)
		elif d > (48 if not inn else 26) and not boss_on:
			f.seen = false
			f.mode = "idle"
		if f.seen:
			danger = minf(1, danger + dt * 2)
		var style: String = S.style
		var ranged: bool = style == "shoot"
		if f.pows.size() > 0 and f.seen and f.stun <= 0 and f.ice <= 0 and f.root <= 0:
			use_power(f, me, d, dt * pace)
		if body.has_meta("halo"):
			if body.has_meta("bubble"):
				body.get_meta("bubble").visible = f.shell > 0
			body.get_meta("halo").set_shader_parameter("k", (1.9 if "rage" in f.pows and f.hp < f.max * 0.5 else 1.0))
		if f.ice > 0:
			body.pose("block")
			em.albedo_color = Color(0.6, 1.6, 2.2)
		elif f.stun > 0:
			body.pose("hurt")
			em.albedo_color = Color(2, 2, 0.6)
		elif f.mode == "wind":
			var T: float = S.wind * (1.0 - 0.022 * Lore.ORDER.find(id)) / quick
			var slam: bool = f.big and f.combo % 3 == 2
			if slam:
				T *= 1.25
				if not f.hit:
					f.hit = true
					ring(f.p, 4.4, T - f.t, f.dmg, "slam")
			body.pose(["a1w", "a2w", "a3w"][f.combo % 3])
			body.heading = atan2(-to.z, to.x)
			em.albedo_color = Color(3.2, 0.5, 0.3)
			if f.t > T:
				f.mode = "hit"
				f.t = 0
				f.hit = slam
				f.dir = to.normalized()
				Game.play("slash", 0.7)
				if ranged:
					f.hit = true
					shoot(f.p + Vector3(0, 1.3 * S.size, 0), (me + Vector3(0, 0.9, 0) - f.p - Vector3(0, 1.3 * S.size, 0)).normalized() * 9.5, f.dmg, S.eye)
		elif f.mode == "hit":
			body.pose(["a1", "a2", "a3"][f.combo % 3])
			go = Vector3(cos(body.heading), 0, -sin(body.heading))
			var T2 := 0.42
			match style:
				"pounce":
					go = f.dir
					spd = 11.0 if f.t < 0.42 else 0.0
					T2 = 0.75
				"dive":
					go = f.dir
					spd = 10.0 if f.t < 0.6 else 2.0
					T2 = 0.8
				"shoot": spd = 0.0
				_: spd = (13.0 if f.get("boss", false) else 7.0) if f.t < 0.16 else 0.0
			var reach: float = S.reach
			if not f.hit and f.t < ((0.28 if f.get("boss", false) else 0.2) if style in ["melee", "big"] else 0.6) and f.p.distance_to(pos) < reach and absf(pos.y - f.p.y) < 1.7:
				f.hit = true
				blow(f)
			if f.t > T2:
				f.combo += 1
				f.t = 0
				if style in ["melee", "big"] and f.combo % 3 != 0 and randf() < (0.7 if f.big else 0.45):
					f.mode = "wind"
					f.hit = false
				else:
					f.mode = "chase"
					f.cd = randf_range(0.9, 1.8) * float(S.rest) * (1.0 - 0.04 * Lore.ORDER.find(id))
		elif f.seen:
			em.albedo_color = calm * 1.6
			body.heading = atan2(-to.z, to.x)
			var close: float = {"pounce": 5.5, "dive": 5.0, "shoot": 9.0}.get(style, 2.5 if f.big else 1.8)
			var blind: bool = inn and not delve.clear(f.p, me)
			if blind:
				go = around(f, me, dt)
				spd = S.speed * 1.1 * quick
			elif d > close + (1.5 if ranged else 0.0):
				go = to.normalized()
				spd = S.speed * (1.0 if d < 12 else 1.25) * quick
				if f.cd > 0 and d < close + 2.4:
					go = to.normalized().rotated(Vector3.UP, 1.45 * (1 if int(f.home.x * 7) % 2 else -1))
					spd = S.speed * 0.45
			elif f.cd <= 0 and attackers < most and not busy and (not inn or delve.clear(f.p, me)):
				f.mode = "wind"
				f.t = 0
				f.hit = false
				attackers += 1
			else:
				var side := 1 if int(f.home.x * 7) % 2 else -1
				go = (-to.normalized() * (0.9 if d < close * 0.7 else 0.1)).rotated(Vector3.UP, 0.4) + to.normalized().rotated(Vector3.UP, 1.5 * side) * 0.7
				spd = S.speed * 0.4
		else:
			em.albedo_color = calm
			if f.t > 4:
				f.t = 0
				f.to = f.home + Vector3(randf_range(-6, 6), 0, randf_range(-6, 6))
			var w: Vector3 = f.to - f.p
			w.y = 0
			if w.length() > 0.6:
				go = w.normalized()
				spd = 1.3
				body.heading = atan2(-go.z, go.x)
		if f.root > 0 or f.stun > 0 or f.ice > 0:
			spd = 0
		var p: Vector3 = f.p + go * spd * dt * pace
		p = push(p, 0.4)
		for o in foes:
			if o != f and o.n and not o.dead:
				var s: Vector3 = p - o.p
				s.y = 0
				if s.length() < 1.15 and s.length() > 0.01:
					p += s.normalized() * (1.15 - s.length()) * 0.5
		var g := top(p + Vector3(0, 0.5, 0))
		var wings: bool = style in ["dive", "shoot"]
		if g < -0.4 and not wings:
			p = f.p
			g = top(p + Vector3(0, 0.5, 0))
		if absf(g - f.p.y) > 1.6 and not wings:
			p = f.p
			g = f.p.y
		g = maxf(g, 0.0) if wings else g
		p.y = lerpf(f.p.y, g, minf(1, dt * 14))
		var moved: float = (p - f.p).length() / maxf(dt, 0.001)
		f.p = p
		body.position = p + (Vector3(randf(), 0, randf()) * 0.05 if f.flash > 0 else Vector3.ZERO)
		body.speed = moved
		if f.mode in ["idle", "chase"] and f.stun <= 0:
			if moved > 0.4:
				var amp := clampf((moved - 1.4) / 4.0, 0, 1)
				body.phase += dt * moved / lerpf(0.2, 0.4, amp) / body.scale.x
				body.stride(amp)
				if body.goal.size() > 1:
					body.goal[0] += 8
			else:
				body.pose("guard" if f.seen else "idle")
		body.mat.set_shader_parameter("aura", 1.6 if f.flash > 0 else (0.9 if f.mode == "wind" else 0.42) + (1.2 if f.ice > 0 else 0.0) + (0.8 if f.marked > 0 else 0.0))
		body.apply(dt, 22.0 if f.mode in ["hit", "wind"] else 12.0)

## Round the corners of the halls.
func around(f: Dictionary, me: Vector3, dt: float) -> Vector3:
	f.path_t -= dt
	if f.path_t <= 0:
		f.path_t = 0.7
		f.path = delve.road(f.p, me)
	var l: PackedVector2Array = f.path
	while l.size() > 1 and Vector2(f.p.x, f.p.z).distance_to(l[0]) < 0.9:
		l.remove_at(0)
	f.path = l
	if l.is_empty():
		return Vector3.ZERO
	return Vector3(l[0].x - f.p.x, 0, l[0].y - f.p.z).normalized()

## The first time you meet a new kind of power, you are told how to beat it.
func teach(f: Dictionary) -> void:
	for k in f.pows:
		if not k in Game.data.met:
			Game.data.met.append(k)
			hud.say("%s monster! %s" % [Lore.FOE_POWERS[k][0], Lore.FOE_POWERS[k][1]], 5.0)
			return

func use_power(f: Dictionary, me: Vector3, d: float, dt: float) -> void:
	f.pw_t -= dt
	if f.pw_t > 0 or f.mode in ["wind", "hit"] or busy:
		return
	f.pw_t = 1.0
	if "blink" in f.pows and d > 3.5 and d < 15:
		f.pw_t = randf_range(5.0, 7.5)
		burst(f.p + Vector3(0, 1, 0), 20, Color(1.6, 0.9, 2.2), 4)
		Game.play("magic", 0.7)
		var q := push(pos - Vector3(sin(cam_yaw), 0, cos(cam_yaw)) * 2.4, 0.5)
		if (room != "delve" or (not delve.nav.is_point_solid(delve.cell(q)) and delve.clear(pos, q))) and absf(top(q + Vector3(0, 1, 0)) - pos.y) < 1.5:
			f.p = Vector3(q.x, top(q + Vector3(0, 1, 0)), q.z)
			burst(f.p + Vector3(0, 1, 0), 20, Color(1.6, 0.9, 2.2), 4)
			f.cd = 0.35
	elif "caller" in f.pows and f.kids < 4 and d < 18:
		f.pw_t = randf_range(8.0, 11.0)
		f.kids += 2
		Game.play("roar", 1.5)
		ambush(f.p, 2 if room == "delve" else 1, ["swarm"])

func blow(f: Dictionary) -> void:
	if not decoy.is_empty() and f.p.distance_to(decoy.p) < f.p.distance_to(pos):
		return
	if guarded(f.p, (30 if f.big else 18) + Lore.ORDER.find(id)):
		if guard_t < 0.24:
			f.stun = 2.2 if not f.big else 1.4
		return
	if safe > 0 or busy:
		return
	hurt(f.dmg * (1.3 if "rage" in f.pows and f.hp < f.max * 0.5 else 1.0), f.p)
	if "frost" in f.pows:
		chill_t = 2.6
		hud.say("Frozen! You are slow for a moment.", 1.4)
	if "venom" in f.pows:
		venom_t = 5.0
	if "drain" in f.pows:
		f.hp = minf(f.max, f.hp + f.dmg * (0.45 if f.get("boss", false) else 1.2))
		burst(f.p + Vector3(0, 1.2, 0), 14, Color(2.0, 0.4, 0.8), 3)

## True when a block, a perfect block or a shield stops the hit.
func guarded(from: Vector3, cost: float) -> bool:
	if shield > 0:
		Game.play("pulse", 1.4)
		return true
	var facing: bool = Vector3(cos(hero.heading), 0, -sin(hero.heading)).dot(Vector3(from.x - pos.x, 0, from.z - pos.z).normalized()) > 0.1
	if guard_t > 0 and facing and act == "" and safe <= 0:
		if guard_t < 0.24:
			energy = minf(100, energy + 12)
			freeze_t = 0.14
			shake = 0.4
			Game.play("chime", 1.3)
			burst(pos.lerp(from, 0.4) + Vector3(0, 1.3, 0), 18, Color(2, 1.8, 1), 6)
			hud.say("Perfect block!", 0.9)
			return true
		if stamina > 16:
			stamina -= cost
			Game.play("thud", 1.5)
			burst(pos.lerp(from, 0.4) + Vector3(0, 1.3, 0), 7, Color(1.6, 1.4, 0.9), 4)
			hp -= 3
			return true
	return false

# ------------------------------------------------------------ flying shots and marks on the ground

func make_more_fx() -> void:
	var dot := SphereMesh.new()
	dot.radius = 0.09
	dot.height = 0.18
	dot.radial_segments = 6
	dot.rings = 3
	var tm := StandardMaterial3D.new()
	tm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tm.albedo_color = Color(2.0, 1.7, 0.7)
	for i in 22:
		var m := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(2, 2)
		q.orientation = PlaneMesh.FACE_Y
		m.mesh = q
		var s := ShaderMaterial.new()
		s.shader = shader("shader_type spatial;\nrender_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, cull_disabled, fog_disabled;\nuniform float k=0.; uniform float line=0.; uniform vec3 c:source_color=vec3(1.,.25,.15);\nvoid fragment(){ vec2 p=UV*2.-1.; float r=line>.5?abs(p.y):length(p); float e=smoothstep(1.,.93,r); float fill=smoothstep(k,k-.05,line>.5?(p.x*.5+.5):r)*.42; float rim=smoothstep(.86,.95,r)*e; ALBEDO=c*(1.2+rim); ALPHA=e*(fill+rim*.95+.14); }")
		m.material_override = s
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.hide()
		add_child(m)
		marks.append({"n": m, "t": -1.0, "T": 1.0, "p": Vector3.ZERO, "r": 1.0, "dmg": 0.0, "kind": "", "dir": Vector3.ZERO})
	var w: String = W0.get("weather", "")
	if w != "":
		weather = CPUParticles3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(0.09, 0.09) if w == "snow" else Vector2(0.13, 0.09)
		weather.mesh = q
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = {"snow": Color("ffffff"), "petals": Color("ffc4d8"), "leaves": Color("e0862f")}[w]
		m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES if w == "snow" else BaseMaterial3D.BILLBOARD_DISABLED
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		weather.material_override = m
		weather.amount = 420 if w == "snow" else 130
		weather.lifetime = 7
		weather.preprocess = 7
		weather.local_coords = false
		weather.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		weather.emission_box_extents = Vector3(22, 1, 22)
		weather.gravity = Vector3(0.25, -0.1, 0.1)
		weather.direction = Vector3(0.3, -1, 0.1)
		weather.spread = 20
		weather.initial_velocity_min = 1.2
		weather.initial_velocity_max = 2.0
		weather.angle_max = 360
		weather.angular_velocity_max = 160
		weather.particle_flag_rotate_y = w != "snow"
		add_child(weather)

func shoot(p: Vector3, v: Vector3, d: float, c: String, size := 0.24) -> void:
	var m := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = size
	s.height = size * 2
	s.radial_segments = 12
	s.rings = 6
	m.mesh = s
	var q := StandardMaterial3D.new()
	q.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	q.albedo_color = Color(c) * 2.0
	m.material_override = q
	m.position = p
	add_child(m)
	shots.append({"n": m, "v": v, "d": d, "t": 0.0, "mine": false})
	Game.play("pulse", 1.3)

## A warning on the ground, then the hit. kind: slam, line or drop.
func ring(p: Vector3, r: float, T: float, d: float, kind: String, dir := Vector3.ZERO, len := 0.0, c := Color("ff3a26")) -> void:
	for m in marks:
		if m.t < 0:
			m.t = 0.0
			m.T = maxf(0.2, T)
			m.p = p
			m.r = r
			m.dmg = d
			m.kind = kind
			m.dir = dir
			m.len = len
			m.n.show()
			var y := top(p + Vector3(0, 0.8, 0)) + 0.09
			if kind == "line":
				var mid := p + dir * len * 0.5
				m.n.position = Vector3(mid.x, y, mid.z)
				m.n.rotation = Vector3(0, atan2(-dir.z, dir.x), 0)
				m.n.scale = Vector3(len * 0.5, 1, r)
			else:
				m.n.position = Vector3(p.x, y, p.z)
				m.n.rotation = Vector3.ZERO
				m.n.scale = Vector3(r, 1, r)
			m.n.material_override.set_shader_parameter("line", float(kind == "line"))
			m.n.material_override.set_shader_parameter("c", c)
			return

func shots_and_marks(dt: float) -> void:
	var pace := 0.35 if slow_t > 0 else 1.0
	for i in range(shots.size() - 1, -1, -1):
		var s: Dictionary = shots[i]
		s.t += dt
		s.n.position += s.v * dt * (1.0 if s.mine else pace)
		var gone: bool = s.t > 4 or s.n.position.y < top(s.n.position + Vector3(0, 0.6, 0)) - 0.1 or (room == "delve" and blocked(s.n.position))
		if s.mine:
			for f in foes:
				if not f.dead and f.n and f.p.distance_to(s.n.position - Vector3(0, 1, 0)) < 1.4:
					harm(f, 30, "magic")
					gone = true
					break
			if boss_on and boss.alive() and boss.near(s.n.position) < 1.0:
				boss.hit(26)
				if i >= shots.size():
					return     # that was the winning blow
				gone = true
		elif s.n.position.distance_to(pos + Vector3(0, 0.95, 0)) < 0.75:
			var from: Vector3 = s.n.position - s.v
			if guard_t > 0 and guard_t < 0.24 or shield > 0:
				guarded(from, 0)
				s.v = -s.v * 1.5
				s.mine = true
				s.t = 0
			else:
				if not guarded(from, 14):
					hurt(s.d, from)
				gone = true
		if gone:
			burst(s.n.position, 8, Color(1.6, 1.2, 1.6), 3)
			s.n.queue_free()
			shots.remove_at(i)
	for m in marks:
		if m.t < 0:
			continue
		m.t += dt * pace
		m.n.material_override.set_shader_parameter("k", clampf(m.t / m.T, 0, 1) * 1.02)
		if m.t >= m.T:
			m.t = -1.0
			m.n.hide()
			var inside_ := false
			var l := pos - (m.p as Vector3)
			l.y = 0
			if m.kind == "line":
				var u := l.dot(m.dir)
				inside_ = u > 0 and u < m.len and (l - m.dir * u).length() < m.r
			else:
				inside_ = l.length() < m.r
			burst(m.p + Vector3(0, 0.4, 0) + (m.dir * m.len * 0.5 if m.kind == "line" else Vector3.ZERO), 16, Color(1.8, 1.0, 0.6), 5)
			shake = maxf(shake, 0.35)
			Game.play("thud", 0.8)
			if inside_ and pos.y < top(pos) + 0.7:
				if shield > 0:
					Game.play("pulse", 1.4)
				else:
					hurt(m.dmg, m.p)

# ------------------------------------------------------------ magic

## A travel snack: heals nearly half, but you stand still while you eat.
func eat() -> void:
	if act != "" or swim:
		return
	if hp >= max_hp() - 1 and food > 90:
		hud.say("You are not hungry now.", 1.6)
		return
	if snacks <= 0:
		hud.say("No food left. Each finished job tonight gives you more." if is_night else "No food left. Go into a house and talk to the people. They share their food.", 3.4)
		return
	snacks -= 1
	act = "cast"
	act_t = 0
	hero.pose("reach")
	hp = minf(max_hp(), hp + max_hp() * 0.45)
	food = minf(100.0, food + 50.0)
	Game.play("chime", 0.9)
	burst(pos + Vector3(0, 1.3, 0), 16, Color(1.6, 2.0, 0.9), 2.5)

## The food bar goes down slowly. The traveller is reminded to eat; an empty bar costs health, but never the last quarter.
func hunger(dt: float) -> void:
	if busy or leaving or finishing or not awake:
		return
	food = maxf(0.0, food - dt * 100.0 / FOOD_TIME)
	food_t -= dt
	var now := 0 if food > 35 else (1 if food > 12 else (2 if food > 0 else 3))
	if now > food_step or (now > 0 and food_t <= 0):
		var k := "Tap Eat" if hud.touch else "Press F"
		var how := "%s to eat." % k if snacks > 0 else ("Finish a job to get food." if is_night else "People inside houses share their food.")
		hud.say("%s %s" % [["", "You are getting hungry.", "You are very hungry!", "Your food bar is empty! You are losing health."][now], how], 4.0)
		Game.play("click", 0.7)
		food_t = [0.0, 60.0, 35.0, 20.0][now]
	food_step = now
	if food <= 0 and hp > max_hp() * 0.25:
		hp = maxf(max_hp() * 0.25, hp - dt * 1.5)

func cast_magic(i: int) -> void:
	var M: Dictionary = Lore.POWERS[id][i]
	if not is_night and not have(M.item):
		hud.say("You have not found this souvenir yet.", 1.6)
		return
	var cost: float = M.cost * perk("magic", 0.75)
	if cools[i] > 0 or energy < cost or act == "cast":
		hud.say("Still recharging..." if cools[i] > 0 else "Not enough energy. Hit enemies to get it back.", 1.4)
		return
	energy -= cost
	cools[i] = M.cool * (1.0 - 0.1 * Game.data.up.magic)
	act = "cast"
	act_t = 0
	safe = maxf(safe, 0.6)
	freeze_t = 0.12
	hero.pose({"stun": "shell", "shield": "coral", "root": "net"}.get(M.kind, "coral"))
	Game.play("magic", [1.0, 1.25, 0.75][i])
	var c := Color(M.color)
	burst(pos + Vector3(0, 1.2, 0), 18, c * 1.8, 5)
	match M.kind:
		"stun":
			Game.play("pulse", 0.6)
			wave_t = 0.0
			wave.position = pos + Vector3(0, 1, 0)
			wave.material_override.set_shader_parameter("col", c)
			shock_at = [pos.x, pos.z, 0.0]
			for f in foes:
				if not f.dead and f.p.distance_to(pos) < 11:
					f.shell = 0
					f.stun = 1.3 if f.big else 2.4
					f.mode = "chase"
		"shield":
			shield = 6.0
			dome.material_override.set_shader_parameter("col", c)
		"root":
			for f in foes:
				if not f.dead and f.p.distance_to(pos) < 14:
					f.shell = 0
					f.root = 3.0 if f.big else 5.5
					burst(f.p + Vector3(0, 0.6, 0), 5, c * 1.8, 2)
		"nova":
			wave_t = 0.0
			wave.position = pos + Vector3(0, 1, 0)
			wave.material_override.set_shader_parameter("col", c)
			for f in foes:
				if not f.dead and f.n and f.p.distance_to(pos) < 9:
					harm(f, 26 + 2 * Lore.ORDER.find(id), "magic")
					f.burn = 3.0
		"seekers":
			for k in 7:
				var m := MeshInstance3D.new()
				var s := SphereMesh.new()
				s.radius = 0.13
				s.height = 0.26
				s.radial_segments = 8
				s.rings = 4
				m.mesh = s
				var q := StandardMaterial3D.new()
				q.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				q.albedo_color = c * 2.0
				m.material_override = q
				m.position = pos + Vector3(0, 1.4, 0)
				add_child(m)
				var a := k * TAU / 7
				seekers.append([m, Vector3(cos(a), 0.7, sin(a)) * 6.0, 4.0])
		"dash":
			var fw := Vector3(cos(hero.heading), 0, -sin(hero.heading))
			for s in 18:
				var np := push(pos + fw * 0.55, 0.34)
				var g := top(np + Vector3(0, 0.6, 0))
				if absf(g - pos.y) > 1.3 or (boss_on and keep_in(np).distance_to(np) > 0.01):
					break
				np.y = g
				pos = np
				burst(pos + Vector3(0, 0.8, 0), 2, c * 1.8, 1.5)
				for f in foes:
					if not f.dead and f.n and f.p.distance_to(pos) < 1.7 and not f in hitlist:
						hitlist.append(f)
						harm(f, 24 + 2 * Lore.ORDER.find(id), "magic")
			hitlist.clear()
			safe = 0.8
		"slow":
			slow_t = 5.0
			hud.say("Time bends.", 1.6)
		"decoy":
			if not decoy.is_empty():
				decoy.n.queue_free()
			var fw := Vector3(cos(hero.heading), 0, -sin(hero.heading))
			var p := push(pos + fw * 3, 0.5)
			p.y = top(p + Vector3(0, 0.6, 0))
			var m := thing("i_" + M.item, p + Vector3(0, 1.2, 0), 3.0)
			decoy = {"n": m, "p": p, "t": 6.0}
	if boss_on and boss.alive():
		boss.magic(i, M.kind)

func magic_things(dt: float) -> void:
	slow_t = maxf(0, slow_t - dt)
	if not decoy.is_empty():
		decoy.t -= dt
		decoy.n.rotation.y += dt * 3
		if decoy.t <= 0:
			for f in foes:
				if not f.dead and f.n and f.p.distance_to(decoy.p) < 5:
					harm(f, 30, "magic")
			burst(decoy.p + Vector3(0, 1, 0), 40, Color(2, 1.4, 2), 7)
			decoy.n.queue_free()
			decoy = {}
	for i in range(seekers.size() - 1, -1, -1):
		var s: Array = seekers[i]
		s[2] -= dt
		var best := Vector3.INF
		var who = null
		for f in foes:
			if not f.dead and f.n and f.p.distance_to(s[0].position) < 22 and f.p.distance_to(s[0].position) < best.distance_to(s[0].position):
				best = f.p + Vector3(0, 1, 0)
				who = f
		if boss_on and boss.alive() and who == null:
			best = boss.chest()
			who = boss
		if who != null:
			s[1] = (s[1] as Vector3).lerp((best - s[0].position).normalized() * 13, minf(1, dt * 5))
		s[0].position += s[1] * dt
		var hit_ := false
		if who != null and s[0].position.distance_to(best) < (1.0 if not who is Node3D else 2.2):
			hit_ = true
			if who is Node3D:
				who.hit(9)
			else:
				harm(who, 14 + Lore.ORDER.find(id), "magic")
		if hit_ or s[2] <= 0:
			s[0].queue_free()
			seekers.remove_at(i)

# ------------------------------------------------------------ the lost powers

func use_relic() -> void:
	var k: String = Game.data.relic
	if k == "":
		hud.say("You have no lost power yet. One sleeps inside %s." % delve.door[4], 2.6)
		return
	if relic_cool > 0 or act == "cast":
		hud.say("%s is still resting..." % Lore.RELICS[k].name, 1.2)
		return
	var M: Dictionary = Lore.RELICS[k]
	relic_cool = M.cool * (1.0 - 0.06 * Game.data.up.magic)
	act = "cast"
	act_t = 0
	safe = maxf(safe, 0.7)
	freeze_t = 0.12
	hero.pose("shell")
	Game.play("magic", 0.6)
	Game.play("thunder", 1.5)
	var c := Color(M.color)
	var fw := Vector3(sin(cam_yaw), 0, cos(cam_yaw))
	hero.heading = atan2(-fw.z, fw.x)
	hero.rotation.y = hero.heading
	burst(pos + Vector3(0, 1.2, 0), 30, c * 2.0, 6)
	var pw := 1.0 + 0.09 * Lore.ORDER.find(id)       # keeps up with the monsters
	var near_ := foes.filter(func(f): return not f.dead and f.n and f.p.distance_to(pos) < 16)
	match M.kind:
		"surge":
			glow_wave(c)
			ring(pos, 2.6, 0.2, 0.0, "line", fw, 15.0, c)
			for f in near_:
				var v: Vector3 = f.p - pos
				v.y = 0
				if v.length() < 14 and (v.normalized().dot(fw) > 0.35 or v.length() < 3):
					harm(f, 42 * pw, "magic")
					f.stun = maxf(f.stun, 1.6)
					for i in 10:
						f.p = push(f.p + v.normalized() * 0.4, 0.4)
		"freeze":
			glow_wave(c)
			for f in near_:
				var v: Vector3 = f.p - pos
				v.y = 0
				if v.length() < 11 and (v.normalized().dot(fw) > 0.2 or v.length() < 4):
					harm(f, 14 * pw, "magic")
					f.ice = 4.5 if not f.big else 2.6
					f.mode = "chase"
		"bloom":
			bloom = {"p": pos, "t": 8.0, "k": 0.0}
			ring(pos, 4.2, 8.0, 0.0, "slam", Vector3.ZERO, 0.0, c)
		"spear":
			ring(pos, 1.3, 0.2, 0.0, "line", fw, 22.0, c)
			for i in 14:
				burst(pos + fw * (1.5 + i * 1.5) + Vector3(0, 1.1, 0), 3, c * 2.4, 2)
			for f in foes:
				if f.dead or not f.n:
					continue
				var v: Vector3 = f.p - pos
				v.y = 0
				var u := v.dot(fw)
				if u > -0.5 and u < 22 and (v - fw * u).length() < 1.7:
					harm(f, 80 * pw, "magic")
		"twin":
			if not twin.is_empty():
				twin.n.queue_free()
			var b: Node3D = Hero3.new()
			add_child(b)
			b.setup(Game.data.hero, person_mat())
			b.roam = true
			b.mat.set_shader_parameter("aura", 1.2)
			b.position = push(pos + fw.cross(Vector3.UP) * 1.2, 0.4)
			if weapon != "" and kit_mesh.has("w_" + weapon):
				b.hold(kit_mesh["w_" + weapon])
			twin = {"n": b, "t": 11.0, "cd": 0.3, "a": 0.0}
		"mark":
			glow_wave(c)
			for f in near_:
				if f.p.distance_to(pos) < 12:
					harm(f, 18 * pw, "magic")
					f.marked = 9.0
		"fury":
			fury_t = 8.0
			stamina = 100
		"chain":
			var from := pos + Vector3(0, 1.4, 0)
			near_.sort_custom(func(a, b): return a.p.distance_to(pos) < b.p.distance_to(pos))
			for f in near_.slice(0, 6):
				var to: Vector3 = f.p + Vector3(0, 1.0, 0)
				for i in 8:
					burst(from.lerp(to, i / 8.0) + Vector3(randf_range(-0.2, 0.2), randf_range(-0.2, 0.2), randf_range(-0.2, 0.2)), 1, c * 2.6, 0.6)
				harm(f, 48 * pw, "magic")
				f.stun = maxf(f.stun, 1.2)
				from = to
		"rewind":
			hp = maxf(hp, past.max() if past.size() > 0 else hp)
			venom_t = 0
			chill_t = 0
			slow_t = maxf(slow_t, 2.5)
			for f in near_:
				if f.p.distance_to(pos) < 9:
					f.stun = maxf(f.stun, 2.2)
			hud.say("A moment ago you were fine. Now you are again.", 2.0)
		"stars":
			for i in 9:
				var p := pos + Vector3(randf_range(-7, 7), 0, randf_range(-7, 7))
				if i < near_.size():
					p = near_[i].p
				star_at(p, 0.35 + i * 0.12, 55 * pw, c)
	if boss_on and boss.alive():
		boss.relic(M.kind, 120 * pw)

func glow_wave(c: Color) -> void:
	wave_t = 0.0
	wave.position = pos + Vector3(0, 1, 0)
	wave.material_override.set_shader_parameter("col", c)

func star_at(p: Vector3, wait: float, d: float, c: Color) -> void:
	var m := thing("i_crystal", p + Vector3(3, 9, 2) if room != "delve" else p + Vector3(0, 4.6, 0), 1.2)
	var tw := create_tween()
	tw.tween_interval(wait)
	tw.tween_property(m, "position", p + Vector3(0, 0.3, 0), 0.25)
	tw.tween_callback(func():
		burst(p + Vector3(0, 0.6, 0), 16, c * 2.0, 6)
		Game.play("thud", 0.8)
		for f in foes:
			if not f.dead and f.n and f.p.distance_to(p) < 2.6:
				harm(f, d, "magic")
		m.queue_free())

func relic_things(dt: float) -> void:
	relic_cool = maxf(0, relic_cool - dt * (1.0 + 0.05 * int(Game.data.stones.spirit)))
	hud.relic_cool = minf(0.98, relic_cool / Lore.RELICS[Game.data.relic].cool) if Game.data.relic != "" else 0.0
	chill_t = maxf(0, chill_t - dt)
	fury_t = maxf(0, fury_t - dt)
	if fury_t > 0:
		hero.power = 0.7 + 0.3 * sin(t * 9)
		if fury_t < 0.05:
			hero.power = 0
	if venom_t > 0:
		venom_t -= dt
		if fmod(venom_t, 1.0) < dt and not busy:
			hp = maxf(1, hp - 2.0 - 0.3 * Lore.ORDER.find(id))
			burst(pos + Vector3(0, 1.2, 0), 5, Color(0.8, 1.8, 0.4), 1.5)
			hud.red = maxf(hud.red, 0.3)
	past_t -= dt
	if past_t <= 0:
		past_t = 0.5
		past.append(hp)
		if past.size() > 14:
			past.pop_front()
	if not bloom.is_empty():
		bloom.t -= dt
		bloom.k += dt
		if bloom.k > 0.5:
			bloom.k = 0.0
			burst(bloom.p + Vector3(randf_range(-3, 3), 0.4, randf_range(-3, 3)), 4, Color(0.9, 2.0, 1.1), 2)
			if bloom.p.distance_to(pos) < 4.3 and hp > 0 and not busy:
				hp = minf(max_hp(), hp + 3.5)
			for f in foes:
				if not f.dead and f.n and f.p.distance_to(bloom.p) < 4.2:
					harm(f, 7.0 * (1.0 + 0.09 * Lore.ORDER.find(id)), "magic")
			if boss_on and boss and boss.alive() and boss.near(bloom.p) < 4:
				boss.hit(6)
		if bloom.t <= 0:
			bloom = {}
	if not twin.is_empty():
		twin.t -= dt
		var b: Node3D = twin.n
		var best := Vector3.INF
		var who = null
		for f in foes:
			if not f.dead and f.n and f.p.distance_to(b.position) < 14 and f.p.distance_to(b.position) < best.distance_to(b.position):
				best = f.p
				who = f
		if who == null and boss_on and boss.alive():
			best = boss.position
			who = boss
		twin.cd -= dt
		twin.a = maxf(0, twin.a - dt)
		var goal_ := best if who != null else pos + Vector3(1.5, 0, 1.0)
		var v := goal_ - b.position
		v.y = 0
		var gap: float = 1.7 if not who is Node3D else 1.6 + boss.tall * 0.35
		if v.length() > gap:
			b.position = push(b.position + v.normalized() * dt * 8.0, 0.35)
			b.phase += dt * 16
			b.speed = 6.0
			b.stride(0.9)
		elif who != null and twin.cd <= 0:
			twin.cd = 0.7
			twin.a = 0.3
			if who is Node3D:
				who.hit(16)
			else:
				harm(who, 22 * (1.0 + 0.09 * Lore.ORDER.find(id)), "heavy")
		else:
			b.pose("a2" if twin.a > 0 else "guard")
		if v.length() > 0.3:
			b.heading = atan2(-v.z, v.x)
		b.position.y = top(b.position + Vector3(0, 1, 0))
		b.apply(dt, 18.0)
		if twin.t <= 0:
			burst(b.position + Vector3(0, 1, 0), 30, Color(2, 1.6, 0.9), 5)
			b.queue_free()
			twin = {}

# ------------------------------------------------------------ the boss

func keep_in(p: Vector3) -> Vector3:
	var A := Vector2(W0.arena[0], W0.arena[1])
	var v := Vector2(p.x, p.z) - A
	if v.length() > W0.arena[2]:
		v = v.normalized() * float(W0.arena[2])
		p.x = A.x + v.x
		p.z = A.y + v.y
	return p

func start_boss() -> void:
	busy = true
	hud.hint = ""
	hud.goal = ""
	checkpoint = pos
	hits_taken = 0
	hud.bars_goal = 1
	Game.play("rumble")
	shake = 1.6
	boss = Boss.new()
	boss.g = self
	add_child(boss)
	boss.rise()
	var b: Dictionary = Lore.BOSS[W0.boss]
	extra_cam = boss.position + Vector3(sin(cam_yaw + 0.5), 0.25, cos(cam_yaw + 0.5)) * -(9.0 + boss.tall * 1.6)
	look_at_ = boss.position + Vector3(0, boss.tall * 0.55, 0)
	hud.say(b.intro, 4.6)
	await get_tree().create_timer(0.2 if quiet else 2.2).timeout
	Game.play("roar")
	Game.play("thunder")
	shake = 1.8
	hud.flash = 0.6
	hud.title(b.name, b.sub, 3.0)
	await get_tree().create_timer(0.2 if quiet else 2.8).timeout
	extra_cam = Vector3.ZERO
	cam_yaw = atan2(boss.position.x - pos.x, boss.position.z - pos.z)
	hud.bars_goal = 0
	boss_on = true
	energy = 100
	hp = max_hp()
	snacks = 3
	food = maxf(food, 70.0)
	busy = false
	hud.show_boss = 1.0
	hud.boss = 1.0
	boss.begin()

func end_boss_fight(won: bool) -> void:
	boss_on = false
	hud.show_boss = 0.0
	if boss:
		boss.leave()
		boss.queue_free()
		boss = null
	if not won:
		P.tries = int(P.get("tries", 0)) + 1
		hud.say("It is still waiting. Watch what breaks its armour.", 3.6)

func boss_beaten() -> void:
	busy = true
	posing = true
	for f in foes:
		if not f.dead and f.n and f.p.distance_to(pos) < 60:
			f.dead = true
			f.t = 0
	hero.pose("win")
	hud.show_boss = 0.0
	var stars := 3 if fallen == 0 and hits_taken <= 6 else (2 if fallen <= 1 else 1)
	var B: Dictionary = Lore.BOSS[W0.boss]
	Game.play("win")
	hud.flash = 1.0
	await get_tree().create_timer(0.2 if quiet else 1.6).timeout
	for s in B.after:
		await speak(s[0], s[1])
	if W0.boss == "keeper":
		await invite()
	boss_on = false
	var first: bool = P.stars == 0
	var c: int = [0, 40, 60, 80][stars]
	earn(c, [0, 2, 4, 6][stars] if first else 1)
	P.stars = maxi(P.stars, stars)
	P.stage = 0
	P.trials = []
	P.cleared = true
	P.erase("tries")
	P.erase("now")
	awake = false
	Game.data.where = "map"
	if not B.reward[0] in Game.data.rewards:
		Game.data.rewards.append(B.reward[0])
	Game.data.last = {"place": id, "stars": stars, "coins": coins_here, "reward": B.reward, "falls": fallen}
	Game.save_game()
	leaving = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if not quiet:
		Game.go("result")

func invite() -> void:
	var small := little_keeper()
	small.position = pos + Vector3(cos(hero.heading), 0, -sin(hero.heading)) * 2.2
	small.rotation.y = hero.heading + PI
	if boss:
		boss.hide()
	await speak("Something small", "...You all had such lovely holidays. I only wanted to come too.")
	var a := 1
	while a != 0:
		a = await hud.choose("There is one empty place in your collection.", ["Come with us on the next one", "Say nothing"]) if not quiet else 0
		if a != 0:
			await speak("Something small", "...I will wait. I am good at waiting.")
	if not "keeper" in Game.data.friends:
		Game.data.friends.append("keeper")
	Game.play("chime")
	burst(small.position + Vector3(0, 0.4, 0), 40, Color(2, 1.8, 1.0), 4)
	await speak("The Night Keeper", "Really? ...Can I sit by the window?")

# ------------------------------------------------------------ every frame

func _process(raw: float) -> void:
	turn_magic(minf(raw, 0.05))
	raw = minf(raw, 0.05)
	freeze_t -= raw
	var dt := raw * (0.08 if freeze_t > 0 else 1.0)
	if not hud.asking:
		t += dt
	hurry = maxf(0, hurry - dt)
	watch_speed(raw)
	if OS.has_feature("web") and not hud.touch:      # browsers let go of the mouse by themselves
		if hud.asking or leaving:
			was_locked = false
		elif Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			was_locked = true
		elif was_locked:
			was_locked = false
			pause()
			return
		elif Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			keys["mouse"] = true
	var esc := tap(KEY_ESCAPE, "esc")
	var tab := tap(KEY_TAB, "diary")
	var want_help = tap(KEY_H, "help") or (show_help and not busy and not hud.asking)
	todo_t -= raw
	if todo_t < 0:
		todo_t = 1.0
		list_todo()
	if esc and pausing and hud.asking:
		hud.chosen.emit(0)
		return
	if (tab or esc) and diary_on:
		hud.chosen.emit(0)
		return
	if esc:
		pause()
		return
	if hud.asking:
		overlay.queue_redraw()
		return
	if (tab or want_help) and not busy and not leaving:
		show_help = false
		diary_on = true
		if want_help:
			await open_help()
		else:
			await open_diary()
		diary_on = false
		keys["mouse"] = true
		return
	save_t += raw
	if save_t > 6.0 and not busy and not quiet:
		save_t = 0.0
		remember()
	if tap(KEY_M, "map"):
		if room != "":
			hud.big_map = false
			hud.say("The map is for outside. Go through the door first.", 2.6)
		else:
			hud.big_map = not hud.big_map
	if tap(KEY_F, "snack") and not busy:
		eat()
	hud.wishes = genie.left() if genie.ready_() else -1
	if tap(KEY_G, "genie") and genie.ready_() and not busy:
		genie.call_him()
	if tap(KEY_T, "relic2") and fighting():
		next_relic()
	if tap(KEY_Q, "swap") and fighting():
		next_weapon()
	var click := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	var hit = (click and not keys.get("mouse", false)) or tap(KEY_J, "hit")
	keys["mouse"] = click
	var use := tap(KEY_E, "use")
	var jump := tap(KEY_SPACE, "jump")
	var roll := (tap(KEY_CTRL, "roll3") and not OS.has_feature("web")) or tap(KEY_C, "roll") or tap(KEY_L, "roll2")
	var guard: bool = down(KEY_K, "block") or (Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED)
	var mv := Vector2.ZERO
	if not busy:
		mv = hud.stick + Vector2(float(down(KEY_D, "right") or down(KEY_RIGHT, "right")) - float(down(KEY_A, "left") or down(KEY_LEFT, "left")), float(down(KEY_S, "back") or down(KEY_DOWN, "back")) - float(down(KEY_W, "fwd") or down(KEY_UP, "fwd")))
		mv = mv.limit_length(1)
	if follow and not busy:
		if mv.length() > 0.2:
			follow = false
		elif not escort.is_empty() and escort.q.n:
			mv = tag_along()
	guard_t = guard_t + dt if guard else 0.0
	step_hero(mv, jump and not busy, hit and not busy and fighting(), roll and not busy, guard and fighting() and not busy, dt)
	if fighting() and not busy:
		if tap(KEY_R, "relic") or tap(KEY_4, "relic4"):
			use_relic()
		for i in 3:
			if tap([KEY_1, KEY_2, KEY_3][i], "s%d" % i):
				cast_magic(i)
	ride_follow(dt)
	think(dt)
	if boss_on and boss and not busy:
		boss.think(dt)
	elif boss:
		boss.idle(dt)
	if room == "house":
		house_logic(use, dt)
	elif room == "hall":
		halls.tick(use, dt)
	elif room == "delve":
		delve.logic(use, dt)
	elif room != "":
		room_logic(use, dt)
	elif is_night:
		show_guides(dt)
		crowd(dt)
		night_logic(use, dt)
	else:
		day_logic(use, dt)
	if room == "" and not busy and not boss_on:
		watch_stones(dt)
		if delve.way_out.p.distance_to(pos) < 2.6 and hud.hint == "":
			hud.hint = "%s to go inside: %s" % ["Tap Use" if hud.touch else "Press E", delve.door[3] if not (halls and halls.joined) else String(halls.plan.tag).trim_prefix("Inside ")]
			if use:
				hud.hint = ""
				if halls and halls.joined:
					halls.enter()
				else:
					delve.enter()
	relic_things(dt)
	ride_logic(use, dt)
	charm_logic(dt)
	money(dt)
	shots_and_marks(dt)
	magic_things(dt)
	tod = move_toward(tod, tod_goal, dt * ((0.4 if quiet else 0.075) if finishing else 0.004))
	paint_t -= raw
	if paint_t <= 0 or finishing or ending != lit_end or room != lit_room:
		paint_t = 0.2
		lit_end = ending
		lit_room = room
		paint_time()
	if room == "house":
		env.ambient_light_color = Color("fff0dc")
		env.ambient_light_energy = 0.52
		env.fog_density = 0.0
	elif room == "hall":
		env.ambient_light_color = Color(halls.plan.light)
		env.ambient_light_energy = halls.plan.glow
		env.fog_light_color = Color(halls.plan.fog)
		env.fog_density = halls.plan.mist
	elif room == "delve":
		env.ambient_light_color = Color(Lore.HALLS[id][8])
		env.ambient_light_energy = 0.70
		env.fog_light_color = Color(Lore.HALLS[id][7])
		env.fog_density = 0.010
	elif room != "":
		env.ambient_light_color = Color(Lore.ROOMS[id].light)
		env.ambient_light_energy = 0.75
		env.fog_light_color = Color(Lore.ROOMS[id].fog)
		env.fog_density = Lore.ROOMS[id].mist
	lamp_t += 1
	if lamp_t % 3 == 0:
		feed_lamps()
	orbit(raw)
	fx(dt)
	grass_patch()
	scenery(dt)
	noise(dt)
	for i in 3:
		cools[i] = maxf(0, cools[i] - dt)
		hud.cool[i] = cools[i] / Lore.POWERS[id][i].cool
	energy = minf(100, energy + dt * (5 + 0.4 * int(Game.data.stones.spirit)))
	for i in 3:
		hud.locked[i] = not is_night and not have(Lore.POWERS[id][i].item)
	hunger(dt)
	hud.snacks = snacks
	hud.food = food / 100
	hud.hp = hp / max_hp()
	hud.energy = energy / 100
	hud.show_play = move_toward(hud.show_play, 1.0 if fighting() else 0.0, raw * 2)
	for q in numbers:
		q[2] += raw
	numbers = numbers.filter(func(q): return q[2] < 0.8)
	overlay.queue_redraw()

## Walking beside a friend: follow their path a few steps behind, looking where they go.
func tag_along() -> Vector2:
	var nd: Node3D = escort.q.n
	var v := nd.position - pos
	v.y = 0
	if v.length() < 2.0:
		return Vector2.ZERO
	var path: PackedVector2Array = escort.path
	var at := nd.position
	if v.length() > 3.5 and escort.i > 1:
		var best := 1e9
		var bi := 0
		for i in range(maxi(0, escort.i - 14), escort.i):
			var dd := path[i].distance_to(Vector2(pos.x, pos.z))
			if dd < best:
				best = dd
				bi = i
		var tg: Vector2 = path[mini(bi + 1, escort.i - 1)]
		at = Vector3(tg.x, pos.y, tg.y)
	var w := at - pos
	w.y = 0
	if w.length() < 0.2:
		return Vector2.ZERO
	cam_yaw = lerp_angle(cam_yaw, atan2(w.x, w.z), 0.03)
	var l := w.normalized()
	var fwd := Vector3(sin(cam_yaw), 0, cos(cam_yaw))
	return Vector2(l.dot(fwd.cross(Vector3.UP)), -l.dot(fwd)) * clampf(v.length() / 3.0, 0.5, 1.0) * (1.0 if riding.is_empty() else 0.72)

func foot_sound(v: float) -> void:
	var s := "sand"
	if room != "":
		s = "stone"
	elif top(pos) > hgt(pos.x, pos.z) + 0.15:
		s = "wood"
	else:
		var q := ground_at(pos.x, pos.z)
		s = "stone" if q.a < 0.5 or q.g > 0.5 else "sand"
	var p: AudioStreamPlayer = steps[s].pick_random()
	p.volume_db = linear_to_db(v) - 5
	p.pitch_scale = randf_range(0.92, 1.1)
	p.play()

func swing_start(k: String, dir: Vector3) -> void:
	act = k
	act_t = 0
	struck = false
	queued = false
	hitlist.clear()
	stamina -= 8
	var f = nearest(4.4 + arm.reach)
	if f:
		hero.heading = atan2(-(f.p.z - pos.z), f.p.x - pos.x)
	elif dir.length() > 0.2:
		hero.heading = atan2(-dir.z, dir.x)

func scenery(dt: float) -> void:
	boats[0].position = Vector3(snappedf(pos.x, 3), 0, snappedf(pos.z, 3))
	boats[1].position = Vector3(snappedf(pos.x, 130), -0.12, snappedf(pos.z, 130))
	motes.position = pos + Vector3(0, 2, 0)
	motes.material_override.albedo_color = Color(1, 0.97, 0.85).lerp(Color(1.8, 1.7, 0.7), smoothstep(0.5, 0.7, tod)).lerp(Color(look.get("spark", "66d9ff")) * 1.8, ending)
	if weather:
		weather.position = pos + Vector3(0, 9, 0)
		weather.emitting = room == ""
	beam.visible = id == "maldives" and room == ""
	if beam.visible:
		beam.material_override.set_shader_parameter("on", smoothstep(0.7, 0.78, tod))
		var ang := t * 0.4
		var dir := Vector3(cos(ang), -0.02, sin(ang))
		beam.position = Vector3(398, hgt(398, 226) + 18, 226) + dir * 110
		beam.basis = Basis(Quaternion(Vector3.UP, -dir))
	for e in peeks:
		if not is_instance_valid(e):
			continue
		var d: float = e.position.distance_to(pos)
		e.visible = d < 60 and d > 8 and not boss_on
		e.rotation.y = atan2(-(pos.z - e.position.z), pos.x - e.position.x)
	if pal:
		var want := pos - Vector3(sin(cam_yaw), 0, cos(cam_yaw)) * -0.4 + Vector3(sin(cam_yaw), 0, cos(cam_yaw)).cross(Vector3.UP) * -1.3
		var v := want - pal.position
		if v.length() > 9:
			pal.position = want
		pal.position += v * minf(1, dt * 2.5)
		pal.position.y = top(pal.position + Vector3(0, 1, 0)) + absf(sin(t * 7)) * 0.12 * clampf(v.length(), 0, 1)
		pal.rotation.y = lerp_angle(pal.rotation.y, atan2(-v.z, v.x) if v.length() > 0.4 else hero.heading, 0.1)

func noise(dt: float) -> void:
	var h := hgt(pos.x, pos.z)
	var shore := clampf(1.15 - h / 9.0, 0.05, 1.0) if room == "" else 0.1
	var town := 0.0
	for f in folk:
		if f.n:
			town = minf(1, town + 0.12)
	var night := smoothstep(0.62, 0.85, tod)
	var want := {"amb_sea": shore * (1.0 if id in ["maldives", "mexico", "home"] else 0.5), "amb_birds": 0.9 * (1 - night) * clampf(h / 5.0, 0.2, 1) * (0.3 if id in ["egypt", "norway"] else 1.0), "amb_night": night * 0.8, "amb_town": town * (1 - night)}
	for k in amb:
		var v: float = db_to_linear(amb[k].volume_db)
		amb[k].volume_db = linear_to_db(maxf(0.001, lerpf(v, want[k], minf(1, dt * 1.6))))
	if leaving:
		return
	var f := smoothstep(0.6, 0.78, tod)
	Game.music.volume_db = linear_to_db(maxf(0.001, cos(f * PI / 2) * 0.5))
	music2.volume_db = linear_to_db(maxf(0.001, sin(f * PI / 2) * 0.6 * (1 - danger * 0.85)))
	if not war:
		war = AudioStreamPlayer.new()
		war.bus = "Music"
		var s: AudioStreamOggVorbis = load("res://assets/battle.ogg")
		s.loop = true
		war.stream = s
		war.volume_db = -60
		add_child(war)
	if danger > 0.05 and not war.playing:
		war.play()
	war.volume_db = linear_to_db(maxf(0.001, danger * 0.6))
	if danger <= 0 and war.playing:
		war.stop()

# ------------------------------------------------------------ marks, map

func draw_overlay() -> void:
	var o := overlay
	var s := o.size
	if hud.bars > 0.3:
		return
	var gold := Color("d9b46a")
	if not busy and room in ["", "house", "hall"] and not boss_on:
		name_tags(o)
	for q in numbers:
		if cam.is_position_behind(q[0]):
			continue
		var at: Vector2 = cam.unproject_position(q[0] + Vector3(0, q[2] * 1.2, 0))
		o.draw_string_outline(hud.cinzel, at, q[1], HORIZONTAL_ALIGNMENT_CENTER, -1, 24, 7, Color(0, 0, 0, 0.8 * (1 - q[2] / 0.8)))
		o.draw_string(hud.cinzel, at, q[1], HORIZONTAL_ALIGNMENT_CENTER, -1, 24, Color(1, 0.9, 0.55, 1 - q[2] / 0.8))
	for e in foes:
		if e.n and e.seen and not e.dead and not cam.is_position_behind(e.p) and e.p.distance_to(pos) < 34 and room in ["", "delve"] and not e.get("boss", false) and (room == "" or delve.clear(e.p, pos)):
			var q := cam.unproject_position(e.p + Vector3(0, 2.15 * e.S.tall, 0))
			var w := 110.0 if e.big else 58.0
			o.draw_rect(Rect2(q - Vector2(w / 2 + 2, 2), Vector2(w + 4, 10)), Color(0.02, 0.03, 0.07, 0.8))
			o.draw_rect(Rect2(q - Vector2(w / 2, 0), Vector2(w * clampf(e.hp / e.max, 0, 1), 6)), Color("e0413f") if e.stun <= 0 else Color("ffd23f"))
			o.draw_rect(Rect2(q - Vector2(w / 2 + 2, 2), Vector2(w + 4, 10)), gold, false, 1)
			if e.pows.size() > 0:
				var nm := " + ".join(PackedStringArray(e.pows.map(func(k): return Lore.FOE_POWERS[k][0])))
				var pc := Color(Lore.FOE_POWERS[e.pows[0]][2])
				o.draw_string_outline(hud.cinzel, q - Vector2(110, 8), nm, HORIZONTAL_ALIGNMENT_CENTER, 220, 16, 6, Color(0, 0, 0, 0.85))
				o.draw_string(hud.cinzel, q - Vector2(110, 8), nm, HORIZONTAL_ALIGNMENT_CENTER, 220, 16, pc)
				for k in e.shell:
					o.draw_circle(q + Vector2((k - (e.shell - 1) * 0.5) * 13, 15), 4.5, Color("ffd86a"), true, -1, true)
	if stamina < 99:
		var c := Vector2(s.x / 2, s.y * 0.72 if not fighting() else s.y - 138)
		o.draw_rect(Rect2(c - Vector2(82, 3), Vector2(164, 9)), Color(0.02, 0.03, 0.07, 0.7))
		o.draw_rect(Rect2(c - Vector2(80, 1), Vector2(160 * stamina / 100, 5)), (Color("ff5a4c") if fmod(t, 0.5) < 0.32 else Color("a8443c")) if winded else (Color("a7e05a") if stamina > 25 else Color("ff8a4c")))
	if room == "hall":
		halls.draw_plan(o)
	if room != "":
		return
	var big: bool = hud.big_map
	var R := 80.0 if not big else (minf(s.x, s.y) - 150.0) / 2
	var at := Vector2(s.x - R - 26, R + 26 + (54 if hud.show_boss > 0 else 0)) if not big else s / 2 + Vector2(0, 22)
	var span := 250.0 if not big else 900.0
	var cp := Vector2(pos.x, pos.z) if not big else Vector2.ZERO
	var shade := Color.WHITE if not is_night else Color(0.50, 0.58, 0.92)
	if big:
		o.draw_rect(Rect2(Vector2.ZERO, s), Color(0.02, 0.05, 0.14, 0.62))
		var fr := Rect2(at - Vector2(R + 22, R + 22), Vector2(R + 22, R + 22) * 2)
		frame_pen(o, fr, Color("6b4526"), Color("d8a552"), 20, 5)
		frame_pen(o, fr.grow(-10), Color("f6e6c2"), Color("a87a3c"), 12, 2)
		o.draw_texture_rect(map_tex, Rect2(at - Vector2(R, R), Vector2(R, R) * 2), false, shade)
		o.draw_rect(Rect2(at - Vector2(R, R), Vector2(R, R) * 2), Color("5a3a1e"), false, 3)
		for k in range(1, 6):
			var g := -R + k * R / 3
			o.draw_line(at + Vector2(g, -R), at + Vector2(g, R), Color(1, 1, 1, 0.10), 1)
			o.draw_line(at + Vector2(-R, g), at + Vector2(R, g), Color(1, 1, 1, 0.10), 1)
		var tw: float = hud.cinzel.get_string_size(W0.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 30).x + 80
		var tr := Rect2(at.x - tw / 2, at.y - R - 58, tw, 50)
		frame_pen(o, tr, Color("b8472f"), Color("ffe3a6"), 25, 3)
		o.draw_string(hud.cinzel, tr.position + Vector2(0, 36), W0.name, HORIZONTAL_ALIGNMENT_CENTER, tw, 30, Color.WHITE)
		var c0 := at + Vector2(R - 62, -R + 66)
		o.draw_circle(c0, 46, Color(0.99, 0.94, 0.82, 0.92), true, -1, true)
		o.draw_arc(c0, 46, 0, TAU, 48, Color("8a5a2a"), 3, true)
		for k in 8:
			var v := Vector2.from_angle(k * PI / 4 - PI / 2)
			var l := 32.0 if k % 2 == 0 else 18.0
			var n2 := v.orthogonal() * 6
			o.draw_colored_polygon(PackedVector2Array([c0 + v * l, c0 + n2, c0 - n2]), Color("c8402f") if k == 0 else Color("6b4526"))
		for q in [["N", Vector2(0, -36)], ["E", Vector2(38, 5)], ["S", Vector2(0, 45)], ["W", Vector2(-38, 5)]]:
			o.draw_string(hud.cinzel, c0 + q[1] + Vector2(-10, 0), q[0], HORIZONTAL_ALIGNMENT_CENTER, 20, 14, Color("3b2a1e"))
	else:
		var pts := PackedVector2Array()
		var uv := PackedVector2Array()
		for i in 64:
			var v := Vector2.from_angle(i * TAU / 64)
			pts.append(at + v * R)
			uv.append((cp + v * span / 2 + Vector2(half, half)) / 900.0)
		o.draw_circle(at + Vector2(0, 3), R + 8, Color(0, 0, 0, 0.35), true, -1, true)
		o.draw_circle(at, R + 7, Color("6b4526"), true, -1, true)
		o.draw_colored_polygon(pts, Color("2b5f86"))
		o.draw_polygon(pts, PackedColorArray([shade]), uv, map_tex)
		o.draw_arc(at, R + 1, 0, TAU, 64, Color("ffd98a"), 3, true)
		o.draw_circle(at + Vector2(0, -R - 1), 11, Color("b8472f"), true, -1, true)
		o.draw_string(hud.cinzel, at + Vector2(-10, -R + 4), "N", HORIZONTAL_ALIGNMENT_CENTER, 20, 13, Color.WHITE)
	var to := func(p: Vector3) -> Vector2: return at + ((Vector2(p.x, p.z) - cp) / (span / 2) * R).limit_length(R * (1.0 if not big else 1.4))
	var h := to.call(pos) as Vector2
	var a := Vector2(sin(cam_yaw), cos(cam_yaw))
	var z := 1.0 if not big else 1.5 + 0.12 * sin(t * 4)
	if big:
		o.draw_circle(h, 20 + 3 * sin(t * 4), Color(1, 0.86, 0.3, 0.30), true, -1, true)
	for q in [[4.0, Color("3b1a10")], [0.0, Color("ffef9a") if big else Color.WHITE]]:
		var k: float = q[0]
		o.draw_colored_polygon(PackedVector2Array([h + a * (12 + k) * z, h + a.rotated(2.5) * (10 + k) * z, h - a * 3 * z, h + a.rotated(-2.5) * (10 + k) * z]), q[1])
	if big:
		var w := 56.0
		frame_pen(o, Rect2(h + Vector2(-w / 2, 22), Vector2(w, 24)), Color("173a5e"), Color("ffe3a6"), 12, 2)
		o.draw_string(hud.cinzel, h + Vector2(-w / 2, 40), "You", HORIZONTAL_ALIGNMENT_CENTER, w, 15, Color.WHITE)

func frame_pen(o: Control, q: Rect2, bg: Color, edge: Color, rad: int, w: int) -> void:
	var b := StyleBoxFlat.new()
	b.bg_color = bg
	b.border_color = edge
	b.set_border_width_all(w)
	b.set_corner_radius_all(rad)
	o.draw_style_box(b, q)

## Names float over people as you come near.
func name_tags(o: Control) -> void:
	var l := []
	if room in ["house", "hall"]:
		if host:
			l.append([host, host_name, "", 0.0])
	elif not is_night:
		for f in folk:
			if f.n and f.n.visible:
				l.append([f.n, f.name, "Give the parcel here" if parcel_for(f) else "", 0.0])
		for q in guides:
			if q.n and is_instance_valid(q.n) and q.n.visible:
				var open: bool = not q.f.told and not have(q.f.id)
				l.append([q.n, q.g.who, ("Needs your help" if errand.is_empty() or errand.q != q else ("Waiting for you" if errand.got < errand.need else "Come and talk to me")) if open else "Your friend", 1.0])
	for q in l:
		q.append(q[0].position.distance_to(pos))
	l = l.filter(func(q): return q[4] < (9.0 if q[2] == "" else 16.0))
	l.sort_custom(func(a, b): return a[4] < b[4])
	for q in l.slice(0, 5):
		var tall: float = q[0].o.head.y + 0.42 if q[0].human else 1.9
		var at: Vector3 = q[0].position + Vector3(0, tall, 0)
		if cam.is_position_behind(at):
			continue
		var c := cam.unproject_position(at)
		var al := clampf(((9.0 if q[2] == "" else 16.0) - q[4]) / 2.0, 0, 1)
		var w: float = hud.cinzel.get_string_size(q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + 30
		var tone: Color = hud.tone(q[1])
		frame_pen(o, Rect2(c - Vector2(w / 2, 30), Vector2(w, 30)), Color(tone, 0.92 * al), Color(1, 0.96, 0.84, al), 14, 2)
		o.draw_string(hud.cinzel, c - Vector2(w / 2, 9), q[1], HORIZONTAL_ALIGNMENT_CENTER, w, 18, Color(1, 1, 1, al))
		if q[2] != "":
			var w2: float = hud.spectral.get_string_size(q[2], HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x + 22
			var hot: bool = q[2] != "Your friend"
			frame_pen(o, Rect2(c + Vector2(-w2 / 2, 3), Vector2(w2, 22)), Color("ffd23f", al) if hot else Color("dff0d8", al), Color(1, 1, 1, al), 11, 1)
			o.draw_string(hud.spectral, c + Vector2(-w2 / 2, 19), q[2], HORIZONTAL_ALIGNMENT_CENTER, w2, 15, Color(0.23, 0.14, 0.08, al))
