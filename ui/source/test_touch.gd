extends SceneTree

var screen := preload("res://ui/interface.gd").new()
var history := []

func _initialize():
	verify.call_deferred()

func press(id: String, finger: int, down := true):
	var e := InputEventScreenTouch.new()
	e.position = screen.touch.center(id)
	e.index = finger
	e.pressed = down
	screen._input(e)

func choose(text: String):
	var i := screen._entries().find(text)
	assert(i >= 0)
	var e := InputEventScreenTouch.new()
	e.position = screen.targets[i].get_center()
	e.pressed = true
	screen._input(e)

func verify():
	screen.mobile = true
	screen.b.profile = "user://touch-ui-%d.tmp" % OS.get_process_id()
	root.add_child(screen)
	screen.command.connect(func(action): history.append(action))
	var state := preload("res://game/director.gd").create()
	var pad = screen.touch
	for safe in [Rect2(0,0,1280,720), Rect2(95,22,1185,654), Rect2(70,0,1140,700)]:
		pad.fit(safe)
		for id in pad.CENTERS:
			assert(safe.encloses(pad.matrix*pad.bounds(id)))
			assert(safe.has_point(pad.center(id)))
	screen.sync("title",state,null,false)
	assert(screen.low_quality)
	screen._open("config")
	var e := InputEventScreenTouch.new()
	e.position = screen.targets[0].get_center()
	e.pressed = true
	screen._input(e)
	assert(not screen.low_quality)
	screen.b.low_quality = true
	screen.b.load_settings()
	assert(not screen.low_quality)
	choose("Retour")
	assert(screen.page == "" and screen.b.tutorial)
	choose("Initiation")
	assert(not screen.b.tutorial)
	screen.sync("pause",state,null,true)
	choose("Rejouer l’initiation")
	assert(history.pop_back() == "replay_tutorial")
	state.lesson = {"action":"left+jump","step":2,"total":10,"text":"Franchis la caisse."}
	state.practice = true
	screen.sync("play",state,null,true)
	screen.sync("pause",state,null,true)
	choose("Retour à la partie")
	assert(history.pop_back() == "leave_practice")
	state.practice = false
	screen.sync("play",state,null,true)
	screen.sync("pause",state,null,true)
	choose("Passer l’initiation")
	assert(history.pop_back() == "skip_tutorial")
	choose("Rappeler l’objectif")
	assert(history.pop_back() == "remind")
	assert(screen.Guidance.caption(screen,"[jump] et [use]") == "Saut et Agir")
	assert(screen.Guidance.caption(screen,"[left] sous la poutre") == "← sous la poutre")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(screen.b.profile))
	screen.sync("play",state,null,true)
	press("left",0)
	press("run",1)
	press("jump",2)
	press("jump",2,false)
	var input := screen.controls()
	assert(input.jump and input.run and input.axis == -1.)
	assert(not screen.controls().jump)
	# Même saut en course sans avoir besoin d’un troisième doigt.
	var drag := InputEventScreenDrag.new()
	drag.index = 1
	drag.position = pad.center("run").lerp(pad.center("jump"),0.5)
	screen._input(drag)
	assert(screen.controls().run)
	drag.position = pad.center("jump")
	screen._input(drag)
	input = screen.controls()
	assert(input.jump and input.run and input.axis == -1.)
	assert(not screen.controls().jump)
	press("jump",1,false)
	assert(not screen.controls().run)
	press("run",1)
	press("pause",3)
	assert(history == ["pause"])
	assert(screen.controls() == preload("res://game/director.gd").IDLE)
	screen.queue_free()
	# Attendre la sortie de l’arbre avant de laisser le mixeur libérer les Ogg.
	await screen.tree_exited
	await create_timer(.35).timeout
	print("OK · zones sûres, préférence mobile isolée, commandes simultanées, pause, initiation et rappel")
	quit()
