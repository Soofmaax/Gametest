extends "res://view/quays.gd"
## Vue 3D de la mission. La simulation reste propriétaire de toutes les poses,
## des objets et de l'horloge, y compris pendant une reprise de checkpoint.

const Actor = preload("res://view/actor.gd")

const Rehearsal = preload("res://view/rehearsal.gd")
const LowDetail = preload("res://view/low_detail.gd")
var low_quality := false
var detail: LowDetail
var establishing := false
var camera := Camera3D.new()
var runner := Actor.new()
var guards := []
var exercise := Rehearsal.new()
var gate:Node3D
var lock_light:Node3D
var door:Node3D
var cart:Node3D
var apparatus := []
var apparition:Node3D
var missile:Node3D
var focus := Vector3.ZERO
var zoom := 0.0
var following := false


func _ready() -> void:
	build_quays()
	add_child(camera)
	camera.current = true
	add_child(runner)
	runner.build(false)
	build_gate()
	build_shadow()
	missile = make_object({"x":0., "y":0., "kind":"can"})
	add_child(exercise)
	exercise.build(make_crate(Rehearsal.BOX_X,false),make_object({"x":0., "y":0., "kind":"can"}))


func set_low_quality(enabled: bool) -> void:
	low_quality = enabled
	# Les accessoires ne sont construits qu'au premier sync().
	if not cart:
		return
	if enabled and not detail:
		detail = LowDetail.new()
		detail.setup(self)
	if detail and detail.enabled != enabled:
		detail.apply(self,enabled)
		detail.road.set_shader_parameter("rainy",shower.visible)
		detail.road.set_shader_parameter("clock",asphalt.get_shader_parameter("clock"))


func project(x:float,y:float) -> Vector2:
	return camera.unproject_position(Vector3(x,y,0))


func configure(s:Dictionary) -> void:
	cart = make_crate(s.cart,true)
	for x in s.blocks:
		if x != Rehearsal.BOX_X:
			make_crate(x,false)
	for obj in s.objects:
		apparatus.append(make_object(obj))
	flush()


func sync(s:Dictionary,dt:float,reduced:bool) -> void:
	if not cart:
		configure(s)
		set_low_quality(low_quality)
	var t:float = s.time
	var p:Dictionary = s.p
	sync_industry(s.module,t,reduced)
	asphalt.set_shader_parameter("clock",t)
	set_weather(s.get("rain", true))
	if low_quality:
		detail.road.set_shader_parameter("clock",t)
		detail.road.set_shader_parameter("rainy",shower.visible)
	if shower.visible:
		rain.set_shader_parameter("clock",t)
	asphalt.set_shader_parameter("walker",Vector2(p.x,float(p.y<.03 and absf(p.vx)>.12)))
	cart.position.x = s.cart
	gate.position.y = 4.1*s.gate/3.
	lock_light.visible = s.gate<=0 or (s.gate<3 and not reduced and sin(t*14) > 0)
	door.rotation.y = -1.54 if s.door else 0.
	apparition.visible = s.apparition
	apparition.position = Vector3(72. - (6.-s.radio_left)*2.1, 4.1 if p.y>3. else .1, -.86)
	animate_toss(s.toss)
	runner.pose(p,t,dt)
	runner.pack.visible = s.module
	var danger := false
	for i in maxi(guards.size(),s.agents.size()):
		if i >= guards.size():
			var actor := Actor.new()
			add_child(actor)
			actor.build(true)
			guards.append(actor)
			if detail:
				detail.collect(actor)
				detail.apply(self,low_quality)
		var present:bool = i < s.agents.size() and s.agents[i].state!="disabled"
		guards[i].visible = present
		if not present:
			continue
		var guard:Dictionary = s.agents[i]
		guards[i].pose(guard,t,dt)
		guards[i].trim_beam(s,guard)
		if guard.state=="chase" and absf(guard.x-p.x)<16.:
			danger = true
	for i in s.objects.size():
		var obj:Dictionary = s.objects[i]
		var item:Node3D = apparatus[i]
		item.visible = obj.active
		if obj.kind=="hide":
			item.visible = p.hidden and absf(p.x-obj.x)<1.9
		elif obj.kind=="lamp":
			if obj.warning:
				item.visible = reduced or sin(t*11)>0
				item.scale.y = .32
			else:
				item.scale.y = 1.
		elif obj.kind in ["A","B"]:
			if reduced:
				item.scale = Vector3.ONE
				continue
			item.scale = Vector3.ONE*(1.+.11*sin(t*9.))
	var lesson: Dictionary = s.get("lesson",{})
	if not lesson.is_empty() and not exercise.trial.visible:
		following = false
	exercise.sync(s,lesson,reduced)
	frame_player(p,t,dt,danger,reduced,lesson)


func animate_toss(toss:Dictionary) -> void:
	missile.visible = not toss.is_empty()
	if missile.visible:
		var u:float = toss.t/.65
		var h := 4. if toss.y>4. and toss.to>=20 and toss.to<=75 else 0.
		missile.position.x = lerpf(toss.from,toss.to,u)
		missile.position.y = lerpf(toss.y,h,u)+u*(1.-u)*7.5
		missile.rotation.z = u*TAU*1.72


func frame_player(p:Dictionary,t:float,dt:float,danger:bool,reduced:bool,lesson:Dictionary) -> void:
	var target := Vector3(p.x+p.dir*3.75,2.38+clampf(p.y*.54,0.,2.5),0.)
	if not lesson.is_empty():
		# L'Agent et la cachette restent ensemble dans le champ même si le
		# joueur fait demi-tour pour se mettre à couvert après le lancer.
		target.y = 1.65 + clampf(p.y*.54,0.,2.5)
		target.x = p.x-3.1
		if p.x<181. and lesson.get("kind","") in ["hide","watch","throw","can"]:
			# Dégager l’espace pour les commandes tactiles en bas de l’écran.
			target.y = 1.27
			target.x = maxf(172.,p.x-4.7)
			if lesson.step >= 9:
				target.x = 175.5
	if p.x<12. or p.x>232.:
		target.x = clampf(target.x,7.,238.)
	if following and absf(focus.x-target.x)<14.:
		var factor := 1.-exp(-dt*5.2)
		focus = focus.lerp(target,factor)
		zoom = lerpf(zoom,1.0 if danger else 0.0,factor*.6)
	else:
		following = true
		focus = target
		zoom = float(danger)
	var shake := 0.0 if reduced else zoom*sin(19.*t)*.034
	# Plan large sur la grille au départ. Le contrôle reste immédiat.
	var wide := 0.0
	if establishing and not reduced and lesson.is_empty():
		wide = (1.-smoothstep(.85,3.8,t)) * smoothstep(194.,201.,p.x)
	camera.fov = 30.0 + zoom*4.3 + wide*14.
	# Changement de perspective léger aux carrefours, caméra toujours
	# du côté libre des façades et dans l'axe du passage praticable.
	var turn := smoothstep(194.,206.,focus.x)-1.38*smoothstep(208.,222.,focus.x)
	var center := focus + Vector3(6.*wide,1.3*wide,0.)
	camera.position = center + Vector3(4.8*turn-.55,3.54+shake,21.)
	camera.look_at(center)


func make_crate(x:float,mobile:bool) -> Node3D:
	var n := pivot(self,x,0,0)
	var base := "21717c" if mobile else "7e6443"
	var edge := ICE if mobile else BRASS
	box(n,0,.62,0,.97,.88,.91,base)
	for y in [.17,1.04]:
		box(n,0,y,0,1.04,.12,.97,"a0896b")
		box(n,0,y,.493,.98,.05,.024,edge)
	for a in [-1,1]:
		box(n,a*.436,.6,.46,.095,.8,.07,"aa8f68")
		if mobile:
			box(n,a*.354,.095,.36,.19,.19,.077,INK,0,true)
			box(n,.04,a*.117+.611,.47,.353,.054,.04,ICE,a*.76)
		else:
			box(n,0,.6,.472,1.08,.083,.045,"b4936b",a*.76)
			box(n,a*.35,.06,0,.12,.12,.78,STEEL)
	if mobile:
		box(n,.492,.82,0,.05,1.16,.5,STEEL)
		box(n,.48,1.38,0,.09,.08,.54,ICE)
	return n


func build_gate() -> void:
	# La grille s'escamote dans le tablier du pont. Sa structure latérale
	# est ouverte côté caméra pour garder la vue sur le plan de jeu.
	gate = pivot(self,214.,0,0)
	for i in 12:
		box(gate,0,1.85,-2.36+i*.302,.104,3.7,.095,"667b81")
	for y in [.14,1.6,3.52]:
		box(gate,0,y,-.7,.2,.11,3.5,"7c8f93")
	block(214,4.23,-.81,.61,.89,4.1,STEEL)
	block(214,1.87,-2.5,.51,3.95,.38,STEEL)
	lock_light = pivot(self,214,3.86,1.27)
	box(lock_light,0,0,0,.57,.125,.11,ORANGE)
	box(lock_light,0,-1.84,-.23,.08,3.76,.08,ORANGE)
	haze(lock_light,0,0,.1,3.45,3.22,ORANGE,.74)
	letters(self,214.,4.51,1.28,"04",ICE,.31)

	door = pivot(self,33.,0,-1.11)
	box(door,0,1.81,1,.22,3.62,2.0,"813f32")
	for y in [.25,.7,1.6,2.,3.05]:
		box(door,0,y,1,.32,.11,2.,STEEL)
		box(door,0,y,2.04,.26,.061,.061,ORANGE)
	box(door,0,1.15,1.76,.53,.106,.08,BRASS)
	box(door,0,2.88,2.05,.14,.6,.048,BRASS)


func build_shadow() -> void:
	apparition = pivot(self,73.,0,-.86)
	apparition.scale *= .68
	box(apparition,0,2.6,0,1.28,3.4,.14,INK,.08,true)
	box(apparition,0,4.4,0,.69,.8,.14,INK,.11,true)
	for side in [-1,1]:
		box(apparition,.39*side,1,0,.37,2.9,.13,INK,.21*side)
		box(apparition,.68*side,2.7,0,.36,1.56,.13,INK,.24*side)
	haze(apparition,0,2,-.18,7.,7.,ICE,.56)


func make_object(obj:Dictionary) -> Node3D:
	var x:float = obj.x
	var y:float = obj.y
	var n := pivot(self,x,y,-.42)
	match obj.kind:
		"A","B":
			n.position.z = .08
			block(x,y+1,-.38,.83,2.,.52,"496472")
			block(x,y+1.35,-.11,.75,1.11,.066,INK)
			block(x,y+1.37,-.04,.078,.45,.08,"baae9b",.19)
			block(x-.15,y+1.03,-.04,.03,.44,.03,"baa082",-.5)
			for h in [1.18,1.56]:
				block(x+.057,y+h,-.04,.18,.126,.112,"c3b9a2",.19)
			block(x,y+2.,-.36,1.02,.16,.74,"779099")
			letters(self,x,y+.51,-.079,obj.kind,BRASS,.45)
			block(x,y+2.18,-.34,.19,.29,.21,"9d5131")
			box(n,0,2.23,-.32,.22,.299,.37,BRASS)
			haze(n,0,2.2,0,3.9,3.9,BRASS,.95)
			haze(n,0,1.21,.17,1.9,2.6,BRASS,.41)
			for side in [-1,1]:
				for d in [0.,.11]:
					box(n,side*(.35+d),2.33,0,.043,.245,.053,BRASS,.31*side)
		"lamp":
			var h := 3.18 if x>20. and x<75. and y<4. else 5.73
			n.position = Vector3(x,y+h,-.67)
			block(x,y+h/2,-1.52,.105,h,.1,STEEL)
			block(x,y+h+.02,-1,.91,.17,1.18,STEEL)
			box(n,0,-.08,.024,.72,.084,.31,ICE)
			haze(n,0,-.1,.35,5.,3.7,ICE,.71)
			haze(n,0,-h*.5,0,9.,h,ICE,.22,.096)
			haze(n,0,-h+.09,.92,9.,.39,ICE,.53)
			var light := OmniLight3D.new()
			n.add_child(light)
			light.position.y = -.51*h
			light.light_color = Color(ICE)
			light.omni_range = 5.5
			light.light_energy = 1.19
		"module":
			block(x,.51,-.44,1.74,1.02,.92,"4c575c")
			block(x,1.06,-.44,2,.07,1.,STEEL)
			letters(self,x,.62,.06,"M – 01","a9ccce",.28)
			box(n,0,1.34,.22,.61,.49,.39,STEEL)
			for j in 3:
				box(n,0,1.2+j*.125,.438,.52,.057,.06,ICE)
			haze(n,0,1.39,.51,3.,3.,ICE,.9)
		"can":
			n.position.z = .33
			box(n,0,.16,0,.19,.31,.16,"d2472c",.09)
			box(n,0,.189,0,.21,.091,.17,BRASS,.09)
			box(n,0,.32,0,.19,.036,.16,ICE,.09)
			haze(n,0,.24,.21,1.9,1.3,BRASS,.52)
		"hide":
			block(x,y+1.31,-1.53,2.86,2.84,.5,INK)
			for side in [-1,1]:
				block(x+1.43*side,y+1.32,-1.03,.22,2.8,.72,STEEL)
				block(x+1.43*side,y+2.41,-.639,.112,.44,.066,"81e1ce")
			block(x,y+2.77,-1.13,3.06,.23,1.23,"466063")
			block(x,y+2.67,-.49,2.94,.035,.086,ICE)
			haze(n,0,2.52,0,4.4,2.42,ICE,.42)
			letters(n,0,2.28,.04,"—   —",ICE,.34)
		"metal":
			if x == 218.:
				# Les sommets correspondent aux trois hauteurs de Nav.stair_height.
				for i in 3:
					var height := .06 if i == 2 else .15
					box(n,0,i*.15+height*.5,.46,3.2-i*.8,height,1.61,STEEL)
			var grate := pivot(n,0,.36,0) if x == 218. else n
			box(grate,0,.049,.46,1.6 if x==218 else 3.12,.084,1.61,"87979c")
			for i in 15:
				if x==218 and abs(i-7)>3: continue
				box(grate,-1.4+i*.2,.1,.42,.089,.047,1.58,INK)
			for i in 6:
				box(grate,(-1.43+i*.51)*(.5 if x==218 else 1.),.081,1.28,.25,.063,.06,ORANGE)
		"glass":
			for i in 28:
				var pos := rng.randf_range(-1.5,1.5)
				var tint := ICE if i%3==0 else "76b3bb"
				box(n,pos,.075,rng.randf_range(-.1,1.22),rng.randf_range(.04,.31),.039,.044,tint,rng.randf_range(-.85,.85))
	return n
