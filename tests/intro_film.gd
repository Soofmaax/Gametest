extends "res://tests/touch.gd"

## Utilisé à la fois pour tester le paquet et pour tourner la démonstration.
## Toutes les actions passent par les boutons de l'interface tactile.
const Learner = preload("res://tests/learner.gd")

func initiation() -> bool:
	var learner := Learner.new()
	var last := 0
	while main.s.get("lesson",{}):
		var task: Dictionary = main.s.lesson
		if task.step != last:
			last += 1
			if task.step != last or main.save.snapshot.lesson.step != last:
				return fail("ordre ou sauvegarde de l’exercice")
			print("Étape ",last," à ",snappedf(main.s.time,.01)," s · ",task.text)
		if task.elapsed > 14. or main.mode != "play" or main.disk_error:
			return fail("blocage à l’exercice %d · %s" % [last,task.text])
		controls(learner.drive(main.s))
		await process_frame
	controls(Pilot.D.IDLE)
	if last != 10 or main.s.radio != "handoff" or not main.s.p.hidden:
		return fail("fin de l’initiation")
	if not main.save.load_disk() or main.save.snapshot.lesson or not main.save.snapshot.p.hidden:
		return fail("point à couvert")
	return true


func check_all() -> bool:
	await create_timer(1.7).timeout
	if not ui.mobile or not ui.b.tutorial or not await choose("Nouvelle mission"):
		return fail("nouvelle mission guidée")
	if not await initiation():
		return false
	if "--extract" in OS.get_cmdline_user_args():
		if not await finish_route("A",true,true):
			return false
		if not await choose("Nouvelle mission") or not await choose("Remplacer la sauvegarde"):
			return fail("nouvelle partie pour B")
		if not await initiation():
			return false
		return await finish_route("B",false,true)
	await create_timer(3.6).timeout
	# Quitter l'abri et commencer la vraie mission.
	tap(ui.touch.center("use"))
	await settle()
	var walk := Pilot.D.IDLE.duplicate()
	walk.axis = -1.
	controls(walk)
	await create_timer(2.1).timeout
	controls(Pilot.D.IDLE)
	if main.mode != "play" or main.s.p.hidden or main.s.p.x >= 174.:
		return fail("sortie à gauche")
	print("OK · initiation tactile, reprise enregistrée et sortie vers Main")
	return true
