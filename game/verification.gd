extends RefCounted
## Contrôle facultatif de l'export. Le fichier du joueur n'est jamais utilisé.
const Pilot = preload("res://game/pilot.gd")

static func run(main) -> void:
	var tree: SceneTree = main.get_tree()
	var path: String = main.save.path
	main.set_physics_process(false)
	var ok := true
	for line in ["A","B"]:
		for roof in [true,false]:
			main.command("new")
			var pilot := Pilot.new()
			var tested_pause := false
			var last_phase := ""
			for i in 420*60:
				var s: Dictionary = main.s
				var previous: int = s.slot
				var input := pilot.drive(s,roof,line)
				main.mode = main.Director.tick(s,input,Pilot.STEP)
				if previous != s.slot:
					main.store()
					ok = ok and main.save.load_disk() and main.save.restore()==main.save.snapshot
				if last_phase != s.phase:
					last_phase = s.phase
					main.render(Pilot.STEP)
					await tree.process_frame
				else:
					s.events.clear()
				if not tested_pause and s.timer > 0.:
					main.command("pause")
					var frozen := s.duplicate(true)
					main._physics_process(Pilot.STEP)
					ok = ok and main.mode == "pause" and s == frozen
					main.command("continue")
					tested_pause = true
				if main.mode != "play":
					break
			ok = ok and tested_pause and main.mode=="won" and main.s.line==line and not main.disk_error
			print("TEST ",line," toit=",roof," ",main.mode," t=",snappedf(main.s.time,.01))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("BLACKOUT TEST ", "OK" if ok else "ECHEC")
	main.mode = "quit"
	main.ui.queue_free()
	await tree.create_timer(.25).timeout
	tree.quit(0 if ok else 1)
