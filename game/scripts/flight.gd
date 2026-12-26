extends Control
## The loading picture: a photo of the next place, a little plane on a dotted line, and a useful tip.
const Look := preload("res://scripts/look.gd")
const TIPS := ["Lost? The Guide lights up a trail of golden arrows.", "Hold the jump button while you fall: your parasol opens.", "Jump again in the air to reach higher places.", "People with \"Needs your help\" under their name know secrets.",
	"Turn the mouse wheel, or pinch with two fingers, to look from closer or from further away.", "Tap a place on the big map and a trail of light leads you there.", "Block just before a hit lands. Then strike back!", "Old carved stones give clues. Your diary keeps them all.",
	"Bikes and scooters are free. Get on and ride!", "Every souvenir becomes a power at night."]
var goal := 0.0
var k := 0.0
var t := 0.0
var photo: Texture2D
var where := ""
var tip := ""
var f1: Font = load("res://assets/cinzel.woff2")
var f2: Font = load("res://assets/spectral.woff2")

func begin(id: String) -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	photo = load("res://art2d/photo_%s.jpg" % id)
	where = "Going home" if id == "home" else "Flying to %s" % id.capitalize()
	tip = TIPS.pick_random()

func _process(dt: float) -> void:
	t += minf(dt, 0.1)
	k = lerpf(k, goal, 0.25)
	queue_redraw()

func words(f: Font, s: String, y: float, z: int, c: Color) -> void:
	while z > 12 and f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, z).x > size.x - 60:
		z -= 1
	draw_string_outline(f, Vector2(0, y), s, HORIZONTAL_ALIGNMENT_CENTER, size.x, z, 8, Color(0.02, 0.03, 0.1, 0.85))
	draw_string(f, Vector2(0, y), s, HORIZONTAL_ALIGNMENT_CENTER, size.x, z, c)

func _draw() -> void:
	var s := size
	var r := maxf(s.x / 640.0, s.y / 360.0) * 1.04
	draw_texture_rect(photo, Rect2(s / 2 - Vector2(320, 180) * r, Vector2(640, 360) * r), false, Color(0.62, 0.66, 0.80))
	draw_rect(Rect2(0, s.y * 0.62, s.x, s.y * 0.38), Color(0.03, 0.05, 0.14, 0.72))
	words(f1, where, s.y * 0.62 + 52, 40, Color("ffe7b0"))
	words(f2, tip, s.y - 34, 22, Color("fff2d0"))
	var a := Vector2(s.x * 0.18, s.y * 0.84)
	var b := Vector2(s.x * 0.82, s.y * 0.84)
	for i in 41:
		var u := i / 40.0
		Look.dot(self, a.lerp(b, u) - Vector2(0, sin(u * PI) * 26), 4.2 if u <= k else 2.6, Color("ffcf4a") if u <= k else Color(1, 1, 1, 0.4))
	var p := a.lerp(b, k) - Vector2(0, sin(k * PI) * 26 + 3 * sin(t * 4))
	draw_set_transform(p, -cos(k * PI) * 0.12, Vector2(1.5, 1.5))
	draw_colored_polygon(PackedVector2Array([Vector2(-20, -3), Vector2(-26, -15), Vector2(-19, -15), Vector2(-10, -4)]), Color("e8502f"))
	draw_colored_polygon(PackedVector2Array([Vector2(-24, 0), Vector2(-14, -6), Vector2(12, -6), Vector2(24, 0), Vector2(14, 6), Vector2(-14, 6)]), Color.WHITE)
	draw_colored_polygon(PackedVector2Array([Vector2(4, 1), Vector2(-10, 17), Vector2(-16, 17), Vector2(-8, 1)]), Color("e8502f"))
	for i in 3:
		Look.dot(self, Vector2(-5 + i * 7, -2), 1.8, Color("2f86c4"))
	draw_set_transform(Vector2.ZERO)
