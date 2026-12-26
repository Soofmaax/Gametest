extends SceneTree

func _initialize():
	go.call_deferred()

func go():
	var main = load("res://mission_01.tscn").instantiate()
	var path := "user://smoke-%d.tmp" % OS.get_process_id()
	main.save.path = path
	root.add_child(main)
	await process_frame
	main.ui.b.tutorial = false
	main.command("new")
	await create_timer(.2).timeout
	main.command("pause")
	var copy: Dictionary = main.s.duplicate(true)
	await create_timer(.2).timeout
	if main.s != copy or main.mode != "pause" or not main.save.load_disk():
		quit(1)
		return
	main.command("restart")
	await create_timer(.1).timeout
	if main.s.time <= 0 or main.s.time > .5 or main.mode != "play":
		quit(2)
		return
	# Utiliser le cycle complet de Mission01, avec rendu et retour automatique.
	main.set_physics_process(false)
	main.s.p.x = 6.
	var input := {"use":true,"axis":0.,"jump":false,"crouch":false,"up":false,"down":false,"run":false}
	main.Director.tick(main.s,input,1./60.)
	main.store()
	for attempt in 20:
		main.s.p.x = 21.
		for i in 250: main._physics_process(1./60.)
		main.s.timer = 1./60.
		for i in 250: main._physics_process(1./60.)
		assert(main.s.agents.size() == 4 and main.s.phase=="B")
		var guard: Dictionary = main.s.agents[2]
		guard.x = main.s.p.x - .2
		guard.dir = 1
		guard.gauge = 100.
		guard.state = "chase"
		for i in 18: main._physics_process(1./60.)
		assert(main.mode == "caught")
		main.render(.016)
		assert(main.street.guards.size() == 4)
		while main.mode == "caught": main._physics_process(1./60.)
		assert(main.s == main.save.snapshot)
		main.render(.016)
		assert(not main.street.guards[2].visible and not main.street.guards[3].visible)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("OK · mission lancée, pause figée, 20 reprises automatiques et aucun renfort dupliqué")
	main.command("quit")
