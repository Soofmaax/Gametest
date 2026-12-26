extends "res://view/kit.gd"
## Accessoires du premier passage et repère d'interaction ancré dans la rue.
## Aucun état de jeu ne dépend des animations ni de la cadence de rendu.

const Interaction = preload("res://game/interactable.gd")
const Layout = preload("res://game/water_street.gd")
const Archive = preload("res://game/archives.gd")
const Nav = preload("res://ai/navigation.gd")
const Tutorial = preload("res://game/tutorial.gd")
const BOX_X := Tutorial.CRATE
const LAMP_X := 192.
const AWNING_X := (Tutorial.BEAM_LEFT + Tutorial.BEAM_RIGHT)*.5

var trial: Node3D
var obstacle: Node3D
var pool: Node3D
var marker: Node3D
var glint: MeshInstance3D
var waves: MeshInstance3D
var landed: Node3D
var emitted := -10.
var range_m := 0.
var previous_time := -1.


func build(extra_crate: Node3D, spent_can: Node3D) -> void:
	obstacle = extra_crate
	landed = spent_can
	trial = pivot(self,0,0,0)
	trial.visible = false
	build_gantry()
	# Éclairage de secours. La largeur visible au sol correspond exactement
	# au rayon évalué par la simulation, même sans les OmniLight sur mobile.
	pool = pivot(trial,LAMP_X,.04,0)
	haze(pool,0,2.89,-.58,2.*Layout.LAMP_RADIUS,5.78,ICE,.21,.08)
	var pavement := MeshInstance3D.new()
	pavement.mesh = QuadMesh.new()
	pavement.scale = Vector3(2.*Layout.LAMP_RADIUS,2.65,1)
	pavement.rotation.x = -PI/2.
	pavement.material_override = ShaderMaterial.new()
	pavement.material_override.shader = preload("res://view/lesson_light.gdshader")
	pool.add_child(pavement)
	# Deux couronnes lumineuses sur la chaussée. Le repère reste fixe,
	# tandis que l'onde sonore part du point d'impact réel.
	marker = pivot(self,0,0,0)
	ring(marker,"ffca65",.399)
	haze(marker,0,.03,.13,2.2,1.05,BRASS,.51)
	glint = haze(self,0,0,.82,1.84,1.8,BRASS,.68)
	waves = ring(trial,"99e7ff",.478)
	waves.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA


func build_gantry() -> void:
	# La traverse repose sur ses étais côté trottoir. La voie reste dégagée
	# côté caméra pour voir le personnage passer sous la bande de sécurité.
	var structure := pivot(trial,AWNING_X,0,0)
	for side in [-1,1]:
		box(structure,1.39*side,.72,-.92,.17,1.44,.19,STEEL)
		box(structure,1.39*side,.15,-.92,.39,.3,.45,"987752")
		box(structure,1.39*side,1.4,-.17,.23,.21,1.58,"836443")
		box(structure,1.06*side,1.,-.92,.108,.97,.14,"94633d",-.78*side)
	box(structure,0,1.43,-.1,3.,.32,1.54,INK)
	box(structure,0,1.66,-.1,3.08,.14,1.57,"766044")
	box(structure,0,1.32,.68,3.,.064,.049,BRASS)
	for i in 10:
		box(structure,-1.34+.296*i,1.47,.69,.124,.23,.057,BRASS,.45)


func ring(parent: Node3D, tint: String, inner: float) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = inner
	torus.outer_radius = .5
	torus.rings = 32
	torus.ring_segments = 4
	node.mesh = torus
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(tint)
	node.material_override = material
	parent.add_child(node)
	return node


func sync(s: Dictionary, lesson: Dictionary, reduced: bool) -> void:
	trial.visible = not lesson.is_empty()
	obstacle.visible = trial.visible
	marker.visible = false
	glint.visible = false
	landed.visible = false
	if not trial.visible:
		emitted = -10.
		nearby(s)
	else:
		for item in s.objects:
			if item.kind == "lamp" and item.x == LAMP_X:
				pool.visible = item.active
				break
		guide(s,lesson)
		sound(s,reduced)
	previous_time = s.time


func select_point(x: float, y: float, width: float, height: float) -> void:
	marker.visible = true
	marker.position = Vector3(x,y+.105,.59)
	marker.scale = Vector3(width,1.,1.24)
	glint.visible = height>0.
	glint.position = Vector3(x,y+height,.79)


func guide(s: Dictionary, lesson: Dictionary) -> void:
	if s.p.hidden:
		return
	var x: float = lesson.get("focus",s.p.x)
	var y: float = lesson.get("y",0.)
	match lesson.get("kind",""):
		"box": select_point(x,y,1.69,1.08)
		"duck": select_point(AWNING_X,y,2.41,.03)
		"hide": select_point(x,y,2.27,2.61)
		"can": select_point(x,y,1.25,.25)
		"walk","run": select_point(x,y,1.7,.08)
		"throw":
			if s.toss.is_empty() and s.p.can:
				select_point(s.p.x + signf(x-s.p.x)*8.,y,1.54,0.)


func nearby(s: Dictionary) -> void:
	if s.p.hidden or not s.prompt or s.phase=="won":
		return
	var action := Interaction.choice(s)
	match action:
		"hide","can","module","A","B":
			var item := Layout.near(s,action,1.56)
			if not item.is_empty():
				var h: float = {"hide":2.65,"can":.28,"module":1.34,"A":1.38,"B":1.38}[action]
				select_point(item.x,item.y,1.26,h)
		"door": select_point(Nav.DOOR,0.,1.15,1.19)
		"cart": select_point(s.cart,0.,1.45,1.26)
		_:
			if Archive.NOTES.has(action):
				select_point(Archive.NOTES[action].x,0.,.97,0.)


func sound(s: Dictionary, reduced: bool) -> void:
	if previous_time > s.time:
		emitted = -10.
	if s.events.has("can"):
		emitted = s.time
		range_m = 8.
		waves.position = Vector3(s.get("can_x",s.p.x),.19,.47)
	elif s.time-emitted>.54 or range_m < 8.:
		for event in s.events:
			if event in ["step","run","metal","land","cart"]:
				emitted = s.time
				range_m = clampf(s.noise*.44,.65,4.4)
				waves.position = Vector3(s.p.x,s.p.y+.19,.47)
				break
	var duration := 1.24 if range_m >= 8. else .52
	var phase := clampf((s.time-emitted)/duration,0.,1.)
	waves.visible = phase < 1.
	if waves.visible:
		var extent := range_m * (.62 if reduced else .25+.75*phase)
		waves.scale = Vector3(extent,2.4,minf(2.4,extent))
		var tint := Color("99e7ff")
		tint.a = .86 * (1.-smoothstep(.48,1.,phase))
		waves.material_override.albedo_color = tint
	if s.has("can_x") and s.toss.is_empty() and not s.p.can:
		landed.position = Vector3(s.can_x,.11,.44)
		landed.rotation.z = PI/2.
		landed.visible = true
