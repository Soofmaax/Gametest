extends Node

const Director = preload("res://game/director.gd")
const Checkpoint = preload("res://game/checkpoint.gd")
const Street = preload("res://view/street.gd")
const Interface = preload("res://ui/interface.gd")

var mode := "title"
var s := Director.create()
var guide := Director.Guide.new()
var suspended := {}
var save := Checkpoint.new()
var street := Street.new()
var ui := Interface.new()
var debug_panel := Label.new()
var delay := 0.
var disk_error := false
var paused_after_capture := false

func _ready() -> void:
	get_tree().auto_accept_quit = false
	var verify := OS.get_cmdline_user_args().has("--verify")
	if verify:
		save.path = "user://verification-%d.tmp" % OS.get_process_id()
	else:
		save.load_disk()
	add_child(street)
	add_child(ui)
	if ui.mobile:
		get_tree().quit_on_go_back = false
		_mobile_quality()
	ui.command.connect(command)
	s.rain = ui.b.downpour
	debug_panel.position = Vector2(32,136)
	debug_panel.add_theme_color_override("font_shadow_color",Color.BLACK)
	debug_panel.hide()
	ui.add_child(debug_panel)
	render(0.)
	print("BLACKOUT / 01   ·   ", mode, "   ·   ", s.objects.size(), " objets")
	if verify:
		preload("res://game/verification.gd").run.call_deferred(self)

func _mobile_quality() -> void:
	street.set_low_quality(ui.low_quality)
	# Le HUD conserve la résolution du téléphone. La simulation reste à 60 Hz.
	get_viewport().scaling_3d_scale = 0.67 if ui.low_quality else 1.0
	if OS.has_feature("android"):
		Engine.max_fps = 30 if ui.low_quality else 60

func _notification(what: int) -> void:
	if not is_node_ready() or mode == "quit":
		return
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		command("quit")
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST and ui.mobile:
		ui.release_touches()
		if mode == "play":
			command("pause")
		elif ui.page != "" or mode == "pause":
			ui._back()
		elif mode == "won":
			command("title")
		elif mode == "title":
			command("quit")
	elif what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]:
		ui.release_touches()
		if mode == "play":
			command("pause")
		elif mode == "caught" and ui.mobile:
			paused_after_capture = true

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo() and event.keycode == KEY_F3:
		debug_panel.visible = not debug_panel.visible

func store() -> void:
	if suspended:
		return
	disk_error = not save.freeze(s)
	if disk_error:
		push_warning("Impossible d’écrire le point de reprise sur disque.")

func start(practice := false) -> void:
	s = Director.create()
	guide = Director.Guide.new()
	s.rain = ui.b.downpour
	if practice or ui.b.tutorial:
		Director.Tutorial.start(s)
		if practice:
			s.practice = true
	store()
	mode = "play"

func leave_practice() -> void:
	if suspended:
		s = suspended.state
		guide = suspended.guide
		suspended = {}
		mode = "pause"

func command(action: String) -> void:
	if mode == "quit":
		return
	match action:
		"new":
			start()
		"replay_tutorial":
			if mode == "pause" and not suspended:
				suspended = {"state":s, "guide":guide}
				start(true)
		"leave_practice":
			leave_practice()
		"skip_tutorial":
			if suspended:
				leave_practice()
			elif s.get("lesson",{}):
				Director.Tutorial.skip(s)
				store()
				mode = "play"
		"remind":
			if s.get("lesson",{}):
				ui.audio.last_line = ""
			else:
				guide.remind(s)
			mode = "play"
		"restart","resume":
			if not save.snapshot.is_empty():
				s = save.restore()
				guide = Director.Guide.new()
				mode = "play"
		"title":
			s = Director.create()
			mode = "title"
		"pause":
			if mode == "play":
				mode = "pause"
		"continue":
			mode = "play"
		"quit":
			shutdown()

func shutdown(code := 0) -> void:
	mode = "quit"
	ui.queue_free()
	await ui.tree_exited
	# Le mixeur libère les lecteurs Ogg en temps réel, même avec --fixed-fps.
	var until := Time.get_ticks_msec() + 200
	while Time.get_ticks_msec() < until:
		await get_tree().process_frame
	get_tree().quit(code)

func _physics_process(dt: float) -> void:
	match mode:
		"title": s.time += dt
		"play":
			var prev: int = s.slot
			var step: int = s.get("lesson",{}).get("step",0)
			mode = Director.tick(s,read_controls(),dt)
			if step:
				if not s.lesson and suspended:
					leave_practice()
				elif step != s.lesson.get("step",0):
					store()
			elif mode == "caught":
				delay = 3.5
			elif mode == "play":
				guide.update(s,dt,ui.b.help_enabled)
				if s.slot != prev:
					store()
		"caught":
			delay -= dt
			if delay <= 0.:
				command("restart")
				if paused_after_capture:
					paused_after_capture = false
					command("pause")
		"won": s.radio_left = maxf(0.,s.radio_left-dt)

func read_controls() -> Dictionary:
	return ui.controls()

func render(dt: float) -> void:
	if ui.mobile and street.low_quality != ui.low_quality:
		_mobile_quality()
	if mode == "title":
		s.rain = ui.b.downpour
	street.establishing = mode != "title"
	street.sync(s,dt,ui.reduced)
	ui.sync(mode,s,street,not save.snapshot.is_empty())
	s.events.clear()
	if debug_panel.visible:
		debug_panel.text = "%s   x %.1f   y %.1f   lumière %.1f   bruit %.1f   CP %d" % [
			mode,s.p.x,s.p.y,s.light,s.noise,s.slot]
		for a in s.agents:
			debug_panel.text += "\n%.1f / %.1f    %s    %.0f   %s" % [a.x,a.y,a.state,a.gauge,a.link]
	if disk_error:
		debug_panel.visible = true
		debug_panel.text = "Sauvegarde indisponible sur disque. Reprise en mémoire uniquement."

func _process(dt: float) -> void:
	if mode != "quit":
		render(dt if mode in ["title","play"] else 0.)
