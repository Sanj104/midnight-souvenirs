extends RefCounted
## What every scene shares about the picture: shaders are compiled once, textures are decoded once,
## and noise is read from one small baked picture instead of being worked out for every pixel.
const W := "res://world/"
static var shaders := {}
static var pics := {}
static var pic_size := 1024
static var noise_tex: Texture2D
static var rows: Array = []
static var row_of := {}

static func shader(code: String) -> Shader:
	if not shaders.has(code):
		var s := Shader.new()
		s.code = code
		shaders[code] = s
	return shaders[code]

static func noise() -> Texture2D:
	if not noise_tex:
		noise_tex = load(W + "noise.png")
	return noise_tex

## The largest side a surface picture may have on this device.
static func limit(small: bool) -> void:
	var s := 512 if small else 1024
	if s != pic_size:
		pic_size = s
		pics.clear()

static func image(n: String, side := 0) -> Image:
	var im: Image = (load(W + n + ".jpg") as Image).duplicate()
	if side > 0:
		if im.get_format() != Image.FORMAT_RGB8:
			im.convert(Image.FORMAT_RGB8)
		if im.get_width() != side or im.get_height() != side:
			im.resize(side, side, Image.INTERPOLATE_BILINEAR)
	elif maxi(im.get_width(), im.get_height()) > pic_size:
		var k := float(pic_size) / maxi(im.get_width(), im.get_height())
		im.resize(int(im.get_width() * k), int(im.get_height() * k), Image.INTERPOLATE_BILINEAR)
	im.generate_mipmaps()
	return im

static func has(n: String) -> bool:
	return ResourceLoader.exists(W + n + ".jpg")

static func tex(n: String) -> Texture2D:
	if pics.has(n):
		return pics[n]
	var t: Texture2D = null
	if has(n):
		var r = load(W + n + ".jpg")
		t = ImageTexture.create_from_image(image(n)) if r is Image else r
	elif ResourceLoader.exists(W + n + ".png"):
		t = load(W + n + ".png")
	pics[n] = t
	return t

## Runs a job for every number: on all processor cores where there are threads, and in small bites
## between frames where there are none, so that the loading picture keeps moving.
static func spread(job: Callable, count: int, from: float, to: float) -> void:
	var tree: SceneTree = Engine.get_main_loop()
	if OS.has_feature("threads"):
		var g := WorkerThreadPool.add_group_task(job, count, -1, true)
		while not WorkerThreadPool.is_group_task_completed(g):
			Game.progress(lerpf(from, to, float(WorkerThreadPool.get_group_processed_element_count(g)) / maxi(1, count)))
			await tree.process_frame
		WorkerThreadPool.wait_for_group_task_completion(g)
		return
	var t0 := Time.get_ticks_msec()
	for i in count:
		job.call(i)
		if Time.get_ticks_msec() - t0 > 60:
			Game.progress(lerpf(from, to, float(i + 1) / count))
			await tree.process_frame
			t0 = Time.get_ticks_msec()

## Decodes many pictures side by side.
static func ready_pics(names: Array, from := 0.0, to := 0.0) -> void:
	var todo := names.filter(func(n): return not pics.has(n) and has(n))
	if todo.is_empty():
		return
	var out := []
	out.resize(todo.size())
	await spread(func(i: int): out[i] = image(todo[i]), todo.size(), from, to)
	for i in todo.size():
		pics[todo[i]] = ImageTexture.create_from_image(out[i])

static func book() -> void:
	if rows.is_empty():
		rows = JSON.parse_string(FileAccess.get_file_as_string(W + "kit_table.json"))
		for i in rows.size():
			row_of[rows[i][0]] = i

## All surfaces of a place in one picture stack, and the table that says what each material looks like.
static func stack(used: Dictionary, from := 0.0, to := 0.0) -> Array:
	book()
	var names := [""]
	var tab := Image.create(256, 3, false, Image.FORMAT_RGBAF)
	for i in used:
		var r: Array = rows[i]
		var l := names.find(r[1])
		if l < 0:
			l = names.size()
			names.append(r[1])
		var c := Color(r[2]).srgb_to_linear()
		var g := Color(r[5]).srgb_to_linear()
		tab.set_pixel(i, 0, Color(c.r, c.g, c.b, l))
		tab.set_pixel(i, 1, Color(g.r, g.g, g.b, r[4]))
		tab.set_pixel(i, 2, Color(r[3], r[6], 0, 0))
	var side := pic_size
	var out := []
	out.resize(names.size())
	var one := func(i: int) -> void:
		var im: Image
		if names[i] == "":
			im = Image.create(side, side, false, Image.FORMAT_RGB8)
			im.fill(Color.WHITE)
			im.generate_mipmaps()
		else:
			im = image(names[i], side)
		out[i] = im
	await spread(one, names.size(), from, to)
	var arr := Texture2DArray.new()
	var typed: Array[Image] = []
	typed.assign(out)
	arr.create_from_images(typed)
	return [arr, ImageTexture.create_from_image(tab)]

## One shader for every building and prop. COLOR.a is the number of the material in the table.
const UBER := "
uniform sampler2DArray pics : source_color, repeat_enable, filter_linear_mipmap_anisotropic; uniform sampler2D book : filter_nearest, repeat_disable; uniform sampler2D ao : repeat_disable, filter_linear_mipmap; uniform sampler2D nz : repeat_enable, filter_linear_mipmap;
uniform float useao = 0.; uniform float on = 0.; uniform float lit = 0.; varying vec3 w; varying float up; varying flat vec4 tint; varying flat vec4 glow; varying flat float wall;
void vertex(){
	int id = int(COLOR.a*255.+.5); tint = texelFetch(book, ivec2(id,0), 0); glow = texelFetch(book, ivec2(id,1), 0); vec4 k = texelFetch(book, ivec2(id,2), 0);
	glow.a *= k.r < .5 ? 0. : (k.r < 1.5 ? on : (k.r < 2.5 ? 1. : 1.+.4*on)); wall = k.r < .5 ? 1. : 0.;
	float ic = step(.5, INSTANCE_CUSTOM.a); tint.rgb *= mix(vec3(1.), INSTANCE_CUSTOM.rgb*2., ic*k.g);
	w = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz; up = ic > .5 ? w.y-MODEL_MATRIX[3].y-INSTANCE_CUSTOM.a+16. : 9.;
}
void fragment(){
	SEE
	vec3 a = texture(pics, vec3(UV, tint.a)).rgb*tint.rgb; vec3 nw = (INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz; ROUGHNESS = 1.;
	float o = mix(1., texture(ao, UV2).r, useao); vec3 L = lampglow(w, nw);
	if(wall > .5){
		float z = texture(nz, w.xz*.045+w.y*vec2(.031,.058)).r; a *= mix(.84, 1.12, z)*mix(.80, 1., smoothstep(-.1, .55, up+z*.5-.15));
		a *= mix(vec3(.50,.52,.68), vec3(1.), smoothstep(.12,.95,o)); AO = (.62+.38*(nw.y*.5+.5))*mix(.6,1.,o);
		float near = 1.-smoothstep(8., 26., -VERTEX.z);
		if(near > 0.){ float lumi = dot(a, vec3(.3,.5,.2)); vec3 px = dFdx(VERTEX), py = dFdy(VERTEX); float hx = dFdx(lumi), hy = dFdy(lumi); vec3 r1 = cross(py, NORMAL), r2 = cross(NORMAL, px); float det = dot(px, r1); NORMAL = normalize(abs(det)*NORMAL - .016*near*sign(det)*(hx*r1 + hy*r2)); }
		ALBEDO = a; EMISSION = a*L + a*lit;
	} else { ALBEDO = a; EMISSION = a*L*.6 + (a*.9+.18)*glow.rgb*glow.a; }
}"
## See-through walls: whatever stands between the camera and the traveller dissolves into fine dots.
const SEE := "vec3 cc = CAMERA_POSITION_WORLD; vec3 cd = hero_g.xyz-cc; float ct = dot(w-cc,cd)/max(dot(cd,cd),.01); if(!IN_SHADOW_PASS && ct < .94 && hero_g.w > 0.){ float rr = length(w-cc-cd*max(ct,0.)); float kk = smoothstep(1.75,.85,rr)*hero_g.w*.97; if(kk > texelFetch(nz, ivec2(mod(FRAGCOORD.xy,256.)), 0).a) discard; }"

## A filled round dot from one shared picture. Many dots become a single draw, unlike draw_circle().
static var dot_tex: Texture2D
static func dot(c: CanvasItem, p: Vector2, r: float, col: Color) -> void:
	if not dot_tex:
		var im := Image.create(128, 128, true, Image.FORMAT_RGBA8)
		for y in 128:
			for x in 128:
				im.set_pixel(x, y, Color(1, 1, 1, clampf((62.0 - Vector2(x - 63.5, y - 63.5).length()) / 1.6 + 0.5, 0, 1)))
		im.generate_mipmaps()
		dot_tex = ImageTexture.create_from_image(im)
	var k := r * 64.0 / 62.0
	c.draw_texture_rect(dot_tex, Rect2(p.x - k, p.y - k, k * 2, k * 2), false, col)
