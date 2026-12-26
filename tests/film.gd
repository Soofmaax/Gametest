extends SceneTree
const Pilot = preload("res://game/pilot.gd")
class Run extends "res://game/mission.gd":
	var pilot := Pilot.new()
	var line := "A"
	var failures := 0
	var elapsed := 0.
	var printed := ""
	var done := false
	var ending := 0
	func _ready():
		super._ready()
		ui.b.tutorial = false
		ui.b.assist = true
		ui.b.sound = true
		ui.b.subtitles = true
		ui.b.downpour = false
		var label := Label.new()
		label.text = "PILOTAGE AUTOMATIQUE    /    "+line
		label.position = Vector2(32,683)
		label.add_theme_font_size_override("font_size",13)
		label.add_theme_color_override("font_color",Color("d2e6ec"))
		label.add_theme_color_override("font_shadow_color",Color.BLACK)
		ui.add_child(label)
	func read_controls() -> Dictionary:
		if failures == 0 and s.slot == 1 and s.p.x < 113:
			return Director.IDLE
		var input := pilot.drive(s,line == "A",line)
		if Pilot.I.choice(s) in ["wire","box","track","air"]:
			input.use = true
		return input
	func _physics_process(dt:float) -> void:
		if done: return
		elapsed += dt
		if mode == "title" and elapsed >= 2.:
			command("new")
		var previous := mode
		super._physics_process(dt)
		if mode=="caught" and previous=="play":
			failures += 1
			pilot = Pilot.new()
		var status: String = mode+"/"+s.phase+"/"+str(s.slot)
		if status != printed:
			print(snappedf(elapsed,.01)," ",status," x=",s.p.x)
			printed = status
		if failures > 1 or elapsed > 400:
			done = true
			get_tree().quit(1)
		if mode == "won" and s.radio_left<=0.:
			ending += 1
			if ending == 1: ui._select()
			if ending == 230: ui.index = 1
			if ending == 455:
				ui.index = 2
				ui._select()
			if ending < 900: return
			done = true
			print("WIN ",s.line," captures ",failures," notes=",s.found)
			DirAccess.remove_absolute(ProjectSettings.globalize_path(save.path))
			command("quit")
func _initialize():
	add_run.call_deferred()
func add_run():
	var m := Run.new()
	m.save.path = "user://film-%d.tmp" % OS.get_process_id()
	m.line = "B" if OS.get_cmdline_user_args().has("B") else "A"
	root.add_child(m)
