extends "res://tests/input_routes.gd"
## --headless --fixed-fps 60 --script res://tests/intro_controls.gd
## La scène reçoit les événements réels de l’InputMap. Seules les préférences
## temporaires sont préparées avant l’ouverture de l’écran titre.
const Learner = preload("res://tests/learner.gd")
const MAP := {
	"left":[KEY_J,-104], "right":[KEY_L,-105], # Stick droit
	"jump":[KEY_K,-4], "run":[KEY_R,-109], # Y et gâchette gauche
	"crouch":[KEY_C,-10], "use":[KEY_F,-11], # LB et RB
	"pause":[KEY_P,-5]
}
var main := preload("res://mission_01.tscn").instantiate()
var prefix := "user://intro-controls-%d-%d" % [OS.get_process_id(),Time.get_ticks_usec()]


func tap(code: int):
	send(code,true)
	send(code,false)
	Input.flush_buffered_events()
	for i in 3:
		await process_frame


func fail(message: String) -> bool:
	printerr("ÉCHEC initiation · ",message," · ",main.mode," · étape ",
		main.s.get("lesson",{}).get("step",0)," · x=",main.s.p.x)
	return false


func parcours(pad: bool) -> bool:
	var device := "manette" if pad else "clavier"
	var accept := -1 if pad else KEY_ENTER
	# La seconde partie a un point de reprise et une confirmation à l’accueil.
	if main.ui.has_save:
		await tap(-13 if pad else KEY_DOWN)
		await tap(accept)
		if main.ui.page != "confirm":
			return fail("confirmation absente")
		await tap(-13 if pad else KEY_DOWN)
	await tap(accept)
	if main.mode != "play" or not main.s.get("lesson",{}):
		return fail("démarrage avec " + device)
	var learner := Learner.new()
	var step := 0
	var seen := {}
	for frame in 90 * 60:
		var lesson: Dictionary = main.s.lesson
		if not lesson:
			break
		if lesson.step != step:
			if lesson.step != step+1:
				return fail("étape omise")
			step = lesson.step
		if main.ui.b.joy != pad:
			return fail("périphérique affiché")
		for action in lesson.action.split("+",false):
			var expected := b.label(MAP[action][int(pad)])
			if main.ui.Guidance.label(main.ui,action) != expected:
				return fail("légende de " + action)
			seen[action] = true
		send_all(learner.drive(main.s),pad)
		await process_frame
		if main.mode != "play":
			return fail("interruption")
	send_all(Pilot.D.IDLE,pad)
	if step != 10 or main.s.lesson or not main.s.p.hidden or main.s.radio != "handoff":
		return fail("sortie de l’initiation")
	if main.disk_error or not main.save.load_disk() or main.save.snapshot.lesson:
		return fail("point de reprise")
	for action in MAP:
		if action != "pause" and not seen.has(action):
			return fail("consigne absente pour " + action)
	await tap(MAP.pause[int(pad)])
	if main.mode != "pause" or main.ui.Guidance.label(main.ui,"pause") != b.label(MAP.pause[int(pad)]):
		return fail("pause réaffectée")
	await tap(-12 if pad else KEY_UP)
	await tap(accept)
	if main.mode != "title":
		return fail("retour à l’accueil")
	print("OK · 10 étapes, légendes, reprise et pause · commandes personnalisées ",device)
	return true


func go():
	main.save.path = prefix + ".save"
	main.ui.b.profile = prefix + ".cfg"
	b.profile = main.ui.b.profile
	for action in MAP:
		for code in MAP[action]:
			b.assign(Binding.ACTIONS.find(action),code)
	root.add_child(main)
	await process_frame
	var ok := await parcours(false) and await parcours(true)
	for suffix in [".cfg",".save",".save.tmp"]:
		var path := ProjectSettings.globalize_path(prefix+suffix)
		if FileAccess.file_exists(path) and DirAccess.remove_absolute(path) != OK:
			ok = false
	main.shutdown(0 if ok else 1)
