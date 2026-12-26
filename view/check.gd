extends SceneTree
## Contrôle déterministe de la vue. Optionnellement enregistrer le rendu via
## -- --out=/dossier_existant avec un périphérique graphique actif.

const Director = preload("res://game/director.gd")
const Street = preload("res://view/street.gd")


func _initialize() -> void:
	exercise.call_deferred()


func exercise() -> void:
	var output := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			output = arg.trim_prefix("--out=")
	var s := Director.create()
	var view := Street.new()
	root.add_child(view)
	view.sync(s,0.,false)
	var original := view.get_child_count()
	var ok := check_scenery(view)
	for x in [201,163,100,75,56,33,6,97,214,240]:
		s.p.x = x if x!=33 else 32.
		s.p.y = 4. if x==56 else (2. if x==75 else 0.)
		s.p.crouch = x == 163
		s.p.hidden = x == 163
		s.p.climb = x == 75
		s.p.dir = 1 if x in [97,214,240] else -1
		s.door = x in [6,33]
		s.gate = 3. if x==240 else 0.
		s.apparition = x == 56
		s.toss = {"from":33.,"to":40.,"y":1.25,"t":.29} if x==33 else {}
		for obj in s.objects:
			if obj.kind in ["A","B"]:
				obj.active = obj.x == s.p.x
			if obj.kind == "lamp":
				obj.warning = x == 214
		view.following = false
		view.sync(s,1./60.,x>=214)
		var feet := view.project(s.p.x,s.p.y)
		ok = ok and root.get_visible_rect().has_point(feet)
		ok = ok and view.gate.position.y >= s.gate and view.runner.position.x==s.p.x
		ok = ok and view.missile.visible==(x==33) and original==view.get_child_count()
		if output:
			await RenderingServer.frame_post_draw
			var path := output.path_join("blackout_%d.png" % x)
			ok = ok and root.get_texture().get_image().save_png(path)==OK
	print("Vue 3D · météo, décor, 10 positions · ", "OK" if ok else "ERREUR")
	quit(0 if ok else 1)


func check_scenery(view: Street) -> bool:
	var state := Director.create()
	state.rain = false
	view.sync(state,0.,false)
	var initial: float = view.wrist.rotation.z
	if view.shower.visible or view.asphalt.get_shader_parameter("rainy") == true:
		return false
	for led in view.indicators:
		if led.visible:
			return false
	state.rain = true
	state.time = .8
	state.module = true
	view.sync(state,1./60.,false)
	if not view.shower.visible or not view.asphalt.get_shader_parameter("rainy"):
		return false
	for led in view.indicators:
		if not led.visible:
			return false
	var animation: float = view.wrist.rotation.z
	var angle: float = view.motors[0].rotation.z
	if is_equal_approx(initial, animation) or is_zero_approx(angle):
		return false
	# La pause ne doit laisser avancer ni les voisins ni la ventilation.
	view.sync(state,0.,false)
	if view.wrist.rotation.z != animation or view.motors[0].rotation.z != angle:
		return false
	state.module = false
	state.time = 0.
	state.rain = false
	view.sync(state,0.,true)
	return (view.wrist.rotation.z == initial and is_zero_approx(view.motors[0].rotation.z)
		and not view.shower.visible and not view.indicators[0].visible)
