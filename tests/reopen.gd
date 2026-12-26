extends SceneTree
# Deux processus distincts. Le premier joue jusqu'au module et quitte.
# Le second reprend à partir du disque, puis s'extrait.
const Pilot = preload("res://game/pilot.gd")
func _initialize():
	play.call_deferred()

func play():
	var args := OS.get_cmdline_user_args()
	assert(args.size()==2 and args[1].is_valid_int())
	var path := "user://reopen-%s.tmp" % args[1]
	var main = load("res://mission_01.tscn").instantiate()
	main.save.path = path
	root.add_child(main)
	main.set_physics_process(false)
	var pilot := Pilot.new()
	var resume: bool = args[0]=="read"
	if resume:
		assert(not main.save.snapshot.is_empty())
		main.command("resume")
		assert(main.s.slot==2 and main.s.phase=="return" and main.s.module)
		assert(main.s.found==["wire","track","air","box"] and main.s.door)
		assert(main.s.reinforce==4. and main.s.timer==0. and main.s.radio=="module")
		assert(not main.s.rain)
	else:
		main.ui.b.downpour = false
		if "tutorial" in main.ui.b: main.ui.b.tutorial = false
		main.command("new")
	for step in 9600:
		var s: Dictionary = main.s
		var c := pilot.drive(s,false,"A")
		var action := Pilot.I.choice(s)
		if Pilot.I.Archives.NOTES.has(action): c.use = true
		var slot: int = s.slot
		main.mode = Pilot.D.tick(s,c,Pilot.STEP)
		if s.slot != slot: main.store()
		s.events.clear()
		assert(main.mode != "caught")
		if not resume and s.slot == 2:
			assert(not main.disk_error)
			print("Écriture avant fermeture au module, PID ",OS.get_process_id())
			await process_frame
			await process_frame
			main.command("quit")
			return
		if resume and main.mode=="won":
			assert(s.line=="A" and s.found.size()==4)
			assert(DirAccess.remove_absolute(ProjectSettings.globalize_path(path))==OK)
			print("Reprise disque et extraction A, PID ",OS.get_process_id())
			await process_frame
			await process_frame
			main.command("quit")
			return
	quit(1)
