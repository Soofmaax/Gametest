extends SceneTree
const D = preload("res://game/director.gd")
const Archive = preload("res://game/archives.gd")
const FilmUI = preload("res://ui/interface.gd")

func _initialize():
	run.call_deferred()

func press(ui, keycode):
	var event := InputEventKey.new()
	event.keycode = keycode
	event.pressed = true
	ui._input(event)

func run():
	var ui := FilmUI.new()
	root.add_child(ui)
	ui.b.profile = "user://dossier-%d.tmp" % OS.get_process_id()
	var s := D.create()
	ui.sync("title",s,null,false)
	ui._open("config",5)
	var original: bool = ui.b.stereo
	press(ui,KEY_ENTER)
	assert(ui.b.stereo!=original)
	ui.index = 6
	original = ui.b.downpour
	press(ui,KEY_ENTER)
	var prefs := FilmUI.BIND.new()
	prefs.profile = ui.b.profile
	prefs.load_settings()
	assert(prefs.downpour!=original and prefs.stereo==ui.b.stereo)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(prefs.profile))
	for line in ["A","B"]:
		for collect in [false,true]:
			s = D.create()
			if collect:
				for id in Archive.NOTES:
					s.p.x = Archive.NOTES[id].x
					assert(D.Interactable.choice(s)==id)
					var before: Array = s.agents.duplicate(true)
					Archive.discover(s,id)
					Archive.discover(s,id)
					assert(s.noise==0. and s.agents==before)
				assert(s.found.size()==4 and s.events.count("neighbor")==1)
			s.phase="won"
			s.line=line
			s.events.clear()
			ui.sync("title",s,null,false)
			ui.sync("won",s,null,false)
			press(ui,KEY_ENTER)
			assert(ui.page=="archive")
			for i in 6:
				assert(i==ui.index)
				if i>=2:
					assert(ui._entries()[i].begins_with("—")== (not collect))
					press(ui,KEY_ENTER)
					if collect and i==2: assert(ui.audio.civil_id=="neighbor")
				ui.canvas.queue_redraw()
				await process_frame
				press(ui,KEY_DOWN)
			press(ui,KEY_ESCAPE)
			assert(ui.page=="" and ui.audio.civil_id=="")
	ui.queue_free()
	await ui.tree_exited
	await create_timer(.35).timeout
	print("OK · dossier sur A et B, 0 ou 4 indices, options, réécoute et absence de doublons")
	quit()
