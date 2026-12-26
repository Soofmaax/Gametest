extends SceneTree

var screen = preload("res://ui/interface.gd").new()
var history: Array = []
var state = {
	"p":{"x":200.0,"y":0.0,"hidden":false},
	"agents":[],"time":10.0,"phase":"A","timer":59.4,
	"prompt":"[use]   Répondre à la ligne A",
	"goal":"Décrocher la ligne A", "target": 98.0,
	"noise":8,"radio":"intro","radio_left":6,"events":["ring","step","metal"],"line":"B"
}

func _initialize():
	go.call_deferred()

func key(k: int, down := true) -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = down
	return e

func pad(index: int, value: float) -> InputEventJoypadMotion:
	var e := InputEventJoypadMotion.new()
	e.axis = index
	e.axis_value = value
	return e

func go():
	screen.b.profile = "user://test-%d.tmp" % OS.get_process_id()
	root.add_child(screen)
	screen.b.defaults(true)
	screen.command.connect(func(action): history.append(action))
	screen.sync("title",state,null,false)
	screen._input(key(KEY_ENTER))
	assert(history == ["new"])
	assert(screen.b.tutorial and screen.b.help_enabled)
	screen._input(key(KEY_DOWN))
	screen._input(key(KEY_ENTER))
	assert(not screen.b.tutorial and screen.page == "")
	screen._input(key(KEY_DOWN))
	screen._input(key(KEY_ENTER))
	assert(screen.page == "help")
	screen._input(key(KEY_ESCAPE))
	assert(screen.index == 2 and screen.page == "")
	screen._input(pad(1,1))
	screen._input(key(KEY_ENTER))
	assert(screen.page == "config")
	screen._input(key(KEY_ENTER))
	assert(screen.page == "bind")
	screen._input(key(KEY_ESCAPE))
	screen._input(key(KEY_ESCAPE))
	assert(screen.page == "" and screen.index == 3)
	screen.sync("play",state,null,true)
	assert(screen.audio.voice.playing)
	screen.sync("pause",state,null,true)
	assert(screen.audio.voice.stream_paused)
	screen.index = screen._entries().find("Rappeler l’objectif")
	screen._input(key(KEY_ENTER))
	assert(history.back() == "remind")
	screen.index = screen._entries().find("Aide contextuelle")
	screen._input(key(KEY_ENTER))
	assert(not screen.b.help_enabled)
	screen.sync("play",state,null,true)
	assert(not screen.audio.voice.stream_paused)
	screen.sync("won",state,null,true)
	for line in screen.LINES:
		var file: AudioStream = load("res://ui/audio/voice_"+line+".ogg")
		assert(file and file.get_length() > 0.5)
	Input.parse_input_event(pad(0,-1.0))
	Input.parse_input_event(pad(5,1.0))
	Input.flush_buffered_events()
	await process_frame

	assert(screen.controls().axis == -1.0 and screen.controls().run)
	Input.parse_input_event(pad(0,0))
	Input.parse_input_event(pad(5,0))
	Input.parse_input_event(key(screen.b.keys[1]))
	Input.parse_input_event(key(screen.b.keys[6]))
	Input.flush_buffered_events()
	await process_frame
	assert(screen.controls().axis == 1.0 and screen.controls().crouch)
	screen.b.assign(0, KEY_D)
	screen.b.assign(5, -1)
	screen.b.assign(2, KEY_W)
	var check = screen.BIND.new()
	check.profile = screen.b.profile
	check.load_settings()
	assert(check.keys[0] == KEY_D and check.keys[1] == KEY_Q)
	assert(check.pad[5] == -1 and check.pad[4] == -111)
	assert(check.hint("[up]") == "[W]")
	assert(not check.help_enabled and not check.tutorial)
	# Les légendes illustrées et les messages utilisent la même affectation.
	screen.b.joy = false
	assert(screen.Guidance.label(screen,"left") == "D")
	assert(screen.Guidance.caption(screen,"[up] vers [left]") == "[W] vers [D]")
	screen.b.joy = true
	assert(screen.Guidance.label(screen,"run") == "A")
	assert(screen.Guidance.caption(screen,"[jump]") == "[RT]")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(check.profile))
	screen.queue_free()
	await process_frame
	await create_timer(.2).timeout
	print("OK · accueil, aide, rappel, légendes, pause audio, voix, clavier, stick et gâchette simulés, réaffectation persistante")
	quit()
