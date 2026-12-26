extends SceneTree
## --headless --fixed-fps 60 --script res://tests/touch.gd -- --touch
## Le pilote n'écrit jamais dans la partie. Ses seules entrées sont des doigts.
const Pilot = preload("res://game/pilot.gd")
const ACTIONS := ["left", "right", "up", "down", "jump", "run", "crouch", "use"]
var main
var ui
var fingers := {}
var prefix := "user://touch-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]


func _initialize():
	run.call_deferred()


func finger(id: int, point: Vector2, down: bool):
	var e := InputEventScreenTouch.new()
	e.index = id
	e.position = root.get_final_transform() * point
	e.pressed = down
	if down:
		fingers[id] = point
	else:
		fingers.erase(id)
	Input.parse_input_event(e)


func drag(id: int, point: Vector2):
	var e := InputEventScreenDrag.new()
	e.index = id
	e.position = root.get_final_transform() * point
	e.relative = root.get_final_transform().basis_xform(point - fingers[id])
	fingers[id] = point
	Input.parse_input_event(e)
	Input.flush_buffered_events()


func tap(point: Vector2):
	finger(9,point,true)
	finger(9,point,false)
	Input.flush_buffered_events()


func controls(c: Dictionary):
	var pressed := [c.axis < 0,c.axis > 0,c.up,c.down,c.jump,c.run,c.crouch,c.use]
	for i in ACTIONS.size():
		if pressed[i] != fingers.has(i):
			finger(i,ui.touch.center(ACTIONS[i]) if pressed[i] else fingers[i],pressed[i])
	Input.flush_buffered_events()


func settle():
	# Traitement du menu, puis dessin des cibles au nouvel emplacement.
	for frame in 3:
		await process_frame


func choose(label: String) -> bool:
	var index: int = ui._entries().find(label)
	if index < 0 or index >= ui.targets.size():
		printerr("Cible absente : ",label," ",ui._entries()," ",ui.targets)
		return false
	tap(ui.targets[index].get_center())
	await settle()
	return true


func fail(message: String) -> bool:
	printerr("ÉCHEC tactile · ",message," · ",main.mode," / ",ui.page,
		" à ",main.s.time," s, x=",main.s.p.x," ",main.s.reason)
	return false


func check_pause(leave: int, back: int) -> bool:
	# La notification survient pendant une course. Aucun relâchement n'est
	# transmis à la scène avant le retour, comme lors d'un verrouillage.
	finger(0,ui.touch.center("left"),true)
	finger(5,ui.touch.center("run"),true)
	Input.flush_buffered_events()
	await settle()
	main.notification(leave)
	await settle()
	if main.mode != "pause" or not ui.audio.voice.stream_paused:
		return fail("perte de focus sans pause complète")
	var frozen: Dictionary = main.s.duplicate(true)
	main.notification(back)
	for i in 12:
		await process_frame
	if main.mode != "pause" or main.s != frozen:
		return fail("simulation active en veille")
	fingers.clear()
	if not await choose("Continuer") or main.mode != "play":
		return fail("retour de veille")
	if main.read_controls() != Pilot.D.IDLE or main.s.time <= frozen.time:
		return fail("entrée bloquée après retour de veille")
	return true


func gestures() -> bool:
	if not await choose("Guide de terrain") or ui.page != "help":
		return fail("guide")
	if not await choose("Retour") or ui.page != "":
		return fail("retour du guide")
	if not ui.b.tutorial or not await choose("Initiation") or ui.b.tutorial:
		return fail("désactivation de l’initiation")
	if not await choose("Nouvelle mission") or main.mode != "play":
		return fail("démarrage")
	finger(0,ui.touch.center("left"),true)
	finger(1,ui.touch.center("run"),true)
	Input.flush_buffered_events()
	for i in 12:
		await process_frame
	if main.s.p.vx > -4.9:
		return fail("course à deux doigts")
	drag(0,ui.touch.center("right"))
	for i in 21:
		await process_frame
	if main.s.p.vx < 4.9:
		return fail("glissement en conservant la course")
	finger(2,ui.touch.center("jump"),true)
	Input.flush_buffered_events()
	await settle()
	if main.s.p.y <= 0. or main.s.p.vx < 4.9:
		return fail("course et saut à trois doigts")
	controls(Pilot.D.IDLE)
	for i in 60:
		await process_frame
	finger(6,ui.touch.center("crouch"),true)
	Input.flush_buffered_events()
	await settle()
	if not main.s.p.crouch:
		return fail("accroupissement")
	controls(Pilot.D.IDLE)
	finger(3,ui.touch.center("down"),true)
	Input.flush_buffered_events()
	if not main.read_controls().down:
		return fail("descendre")
	controls(Pilot.D.IDLE)
	if not await check_pause(Node.NOTIFICATION_APPLICATION_FOCUS_OUT,Node.NOTIFICATION_APPLICATION_FOCUS_IN):
		return false
	tap(ui.touch.center("pause"))
	await settle()
	if main.mode != "pause" or not await choose("Dernier point de reprise"):
		return fail("reprise depuis pause")
	if main.mode != "play" or main.s.p.x != main.save.snapshot.p.x:
		return fail("restauration du premier checkpoint")
	tap(ui.touch.center("pause"))
	await settle()
	if not await choose("Menu principal") or main.mode != "title":
		return fail("menu principal")
	if not await choose("Reprendre") or main.mode != "play":
		return fail("reprise depuis l'accueil")
	main.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await settle()
	if main.mode != "pause" or not await choose("Options"):
		return fail("retour Android en jeu")
	if not ui.low_quality or not await choose("Graphismes allégés") or ui.low_quality:
		return fail("désactivation des graphismes allégés")
	if not await choose("Graphismes allégés") or not ui.low_quality:
		return fail("réactivation des graphismes allégés")
	main.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await settle()
	if ui.page != "" or main.mode != "pause":
		return fail("retour Android depuis les options")
	return await choose("Menu principal") and main.mode == "title"


func route(line: String, high: bool) -> bool:
	# Attendre la fin du changement de menu avant le premier pas piloté.
	main.set_physics_process(false)
	if not await choose("Nouvelle mission") or not await choose("Remplacer la sauvegarde"):
		return fail("confirmation")
	if main.mode != "play" or main.s.rain != ui.b.downpour:
		return fail("nouvelle partie")
	main.set_physics_process(true)
	return await finish_route(line,high,false)


func finish_route(line: String, high: bool, guided: bool) -> bool:
	# Espacer le rafraîchissement 3D pendant le parcours accéléré. Les entrées,
	# les notifications, les checkpoints et la physique restent ceux de Mission01.
	main.set_process(false)
	var pilot := Pilot.new()
	if guided:
		pilot.waited["177out"] = 0. # La démo s’achève déjà à couvert.

	var roof := [false,false]
	for step in 420 * 60:
		var requested := pilot.drive(main.s,high,line)
		if Pilot.I.Archives.NOTES.has(Pilot.I.choice(main.s)):
			requested.use = true
		controls(requested)
		await process_frame
		if main.s.p.y == 4.:
			roof[int(main.s.module)] = true
		if main.mode != "play":
			break
		if step % 60 == 0:
			main.render(Pilot.STEP)
	controls(Pilot.D.IDLE)
	main.set_process(true)
	await settle()
	if main.mode != "won" or main.s.line != line or roof != [high,high]:
		return fail("parcours %s toit=%s" % [line,high])
	if main.disk_error or not main.save.load_disk() or main.save.snapshot.slot != 2:
		return fail("checkpoint sur disque")
	if main.save.snapshot.rain != main.s.rain or not main.save.snapshot.module:
		return fail("état sauvegardé")
	# La scène des voisins se trouve avant le dernier abri d’initiation.
	if not high and main.save.snapshot.found.size() != (3 if guided else 4):
		return fail("indices sur la voie basse")
	if not await choose(ui.Dossier.HEADING) or ui.page != "archive" or not await choose("Retour"):
		return fail("dossier de fin")
	print("OK tactile · ",line," initiation=",guided," toit=",high," pluie=",main.s.rain," temps=",main.s.time)
	return await choose("Menu principal") and main.mode == "title"


func check_all() -> bool:
	if not ui.mobile or not await gestures():
		return fail("commandes et menus")
	print("OK tactile · menus, glissement, trois doigts, pause, focus, retour Android, qualité")
	for high in [true,false]:
		for line in ["A","B"]:
			if not await route(line,high):
				return false
		if high:
			if not await choose("Options") or not await choose("Pluie fictive  ·  nouvelle partie"):
				return fail("réglage météo")
			if not ui.b.downpour or not await choose("Retour"):
				return fail("validation météo")
	if not await choose("Reprendre") or main.mode != "play" or not main.s.module:
		return fail("retour au module")
	if not await check_pause(Node.NOTIFICATION_APPLICATION_PAUSED,Node.NOTIFICATION_APPLICATION_RESUMED):
		return false
	print("OK tactile · verrouillage et reprise au module")
	return true


func run():
	main = load("res://mission_01.tscn").instantiate()
	ui = main.ui
	main.save.path = prefix + ".save"
	ui.b.profile = prefix + ".cfg"
	root.add_child(main)
	await settle()
	var ok := await check_all()
	for suffix in [".save",".save.tmp",".cfg"]:
		var path := ProjectSettings.globalize_path(prefix + suffix)
		if FileAccess.file_exists(path) and DirAccess.remove_absolute(path) != OK:
			ok = false
	main.shutdown(0 if ok else 1)
