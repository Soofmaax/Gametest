extends "res://tests/touch.gd"
## Avec affichage, importer puis lancer --script res://tests/mobile_screens.gd -- --touch.
## Capture le viewport réel (hors bandes de l’écran) et utilise une partie temporaire.
var output_dir := ""

func capture(name: String) -> bool:
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	if frame == null or frame.is_empty():
		return fail("lecture du rendu")
	print(name, " · fenêtre ",root.size," · jeu ",frame.get_size())
	return frame.save_png(output_dir.path_join(name+".png")) == OK

func check_all() -> bool:
	if not ui.mobile or not ui.low_quality or not main.street.low_quality:
		return fail("profil tactile allégé")
	output_dir = "res://builds/android/%dx%d" % [root.size.x,root.size.y]
	if DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output_dir)) != OK:
		return fail("dossier de capture")
	if not await capture("accueil") or not await choose("Options"):
		return false
	if not await capture("options") or not await choose("Retour"):
		return false
	if not await choose("Nouvelle mission") or main.mode != "play":
		return fail("entrée tactile")
	if not main.s.get("lesson",{}) or not await capture("initiation"):
		return fail("première consigne")
	tap(ui.touch.center("pause"))
	await settle()
	if not await capture("pause-initiation") or not await choose("Passer l’initiation"):
		return fail("passage de l’initiation")
	finger(0,ui.touch.center("left"),true)
	finger(1,ui.touch.center("run"),true)
	Input.flush_buffered_events()
	for i in 38:
		await process_frame
	if main.s.p.x >= 200. or not await capture("jeu"):
		return fail("course")
	tap(ui.touch.center("pause"))
	await settle()
	if main.mode!="pause" or not await capture("pause"):
		return fail("pause")
	return true
