extends RefCounted
## Shared look for buttons, panels and labels.
static func box(c: Color, r := 22, border := Color.TRANSPARENT, pad := 14) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(r)
	s.set_content_margin_all(pad)
	if border.a > 0:
		s.border_color = border
		s.set_border_width_all(4)
	return s

static func label(text: String, size: int, c := Color.WHITE, outline := 0) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", c)
	if outline > 0:
		l.add_theme_constant_override("outline_size", outline)
		l.add_theme_color_override("font_outline_color", Color("1d2b53"))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

static func button(text: String, c := Color("ff7a59"), size := 26) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_color_override("font_color", Color.WHITE)
	for st in [["normal", c], ["hover", c.lightened(0.15)], ["pressed", c.darkened(0.15)], ["disabled", Color(0.45, 0.5, 0.6, 0.6)]]:
		var s := box(st[1], 20, Color.TRANSPARENT, 12)
		s.content_margin_left = 24
		s.content_margin_right = 24
		s.border_width_bottom = 5
		s.border_color = (st[1] as Color).darkened(0.25)
		b.add_theme_stylebox_override(st[0], s)
	var f := box(Color.TRANSPARENT, 20, Color.WHITE, 12)
	f.draw_center = false
	b.add_theme_stylebox_override("focus", f)
	return b
