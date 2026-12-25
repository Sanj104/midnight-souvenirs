extends SceneTree
func _initialize():
	for f in ["game","ui","art","lore","beast","hero2d","hero3d","hud2d","walk","boss","place","map","result","menu","intro"]:
		var s = load("res://scripts/%s.gd" % f)
		if s == null or not s.can_instantiate(): printerr("BAD ", f)
	quit()
