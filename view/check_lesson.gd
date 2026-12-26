extends SceneTree
## Contrôle de la vue sans interface. Ajouter -- --out=/dossier_existant
## pour capturer le tutoriel en qualité normale et réduite sous OpenGL.

const Director = preload("res://game/director.gd")
const Tutorial = preload("res://game/tutorial.gd")
const Learner = preload("res://tests/learner.gd")
const Street = preload("res://view/street.gd")
const DT := 1./60.
var output := ""
var failures := 0


func _initialize() -> void:
	exercise.call_deferred()


func expect(condition: bool, label: String) -> void:
	if not condition:
		push_error(label)
		failures += 1


func capture(tag: String) -> void:
	await RenderingServer.frame_post_draw
	var path := output.path_join("lesson_"+tag+".png")
	expect(root.get_texture().get_image().save_png(path)==OK, path)


func exercise() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			output = arg.trim_prefix("--out=")
	var street := Street.new()
	root.add_child(street)
	for low in [false,true]:
		street.set_low_quality(low)
		root.scaling_3d_scale = .67 if low else 1.
		var state := Director.create()
		var pilot := Learner.new()
		Tutorial.start(state)
		var frames := {}
		var view := street.exercise
		street.following = false
		for i in 3000:
			Tutorial.tick(state,pilot.drive(state),DT)
			street.sync(state,DT,false)
			if not state.lesson:
				break
			var lesson: Dictionary = state.lesson
			expect(view.trial.visible and view.obstacle.visible,"Éléments absents")
			var tag := str(lesson.step)
			if lesson.step == 3 and absf(state.p.x-199.5)<.2:
				tag = "duck"
			if lesson.step == 4 and absf(state.p.x-192.)<.2:
				tag = "light"
				expect(view.pool.visible and state.light == 1.,"Éclairage")
			if not state.toss.is_empty() and state.toss.t > .3:
				tag = "arc"
			if view.landed.visible and view.waves.visible:
				tag = "impact"
				expect(is_equal_approx(view.waves.position.x,state.can_x),"Origine du bruit")
			if lesson.step == 10 and state.p.hidden and state.agents[0].x > state.p.x:
				tag = "diversion"
				expect(not view.marker.visible and view.landed.visible,"L'Agent suit la canette")
				var guard := street.project(state.agents[0].x,1.5)
				expect(root.get_visible_rect().has_point(guard),"Patrouille hors champ")
			# La canette passe en vol dès 0,3 s et masque ensuite le repère de départ.
			if tag not in frames and lesson.elapsed >= (.2 if tag == "10" else .42):
				frames[tag] = true
				if output:
					await capture(str(low)+"_"+tag)
			state.events.clear()
		expect(not state.lesson,"Fin du tutoriel")
		expect(not view.trial.visible and not view.obstacle.visible,"Retrait des accessoires")
		for stage in range(1,Tutorial.STEPS.size()+1):
			expect(frames.has(str(stage)),"Étape absente "+str(stage))
		for tag in ["duck","light","arc","impact","diversion"]:
			expect(frames.has(tag),"Action absente "+tag)
		print("Qualité basse ",low," · ",frames.keys())
		for x in [6.,33.6,82.,173.,177.,97.,240.]:
			state.p.hidden = false
			state.p.x = x
			if x in [97.,240.]:
				state.module = true
				Director.Phone.switch(state,"A" if x==97. else "B")
			Director.objective(state)
			street.following = false
			street.sync(state,0.,true)
			expect(view.marker.visible and absf(view.marker.position.x - x)<=1.,"Proximité "+str(x))
			if output:
				await capture(str(low)+"_mission_"+str(int(x)))
		var clean := Director.create()
		Tutorial.start(clean)
		street.sync(clean,0.,false)
		Tutorial.skip(clean)
		street.sync(clean,0.,false)
		expect(not (view.trial.visible or view.marker.visible or view.obstacle.visible),"Passer")
	quit(0 if failures==0 else 1)
