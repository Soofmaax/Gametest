extends "res://view/industry.gd"

var rng := RandomNumberGenerator.new()
var asphalt := ShaderMaterial.new()
var rain := ShaderMaterial.new()
var shower := MultiMeshInstance3D.new()
var sky := Environment.new()
var sun := DirectionalLight3D.new()


func set_weather(rainy: bool) -> void:
	if shower.visible == rainy:
		return
	shower.visible = rainy
	asphalt.set_shader_parameter("rainy", rainy)
	sky.background_color = Color("6c8c95" if rainy else "474766")
	sky.fog_light_color = Color("466575" if rainy else "584f5d")
	sky.ambient_light_color = Color("859fac" if rainy else "9b96a4")
	sun.light_color = Color("bdf8ff" if rainy else "ffd597")



func build_quays() -> void:
	rng.seed = 20030814
	sky.background_mode = Environment.BG_COLOR
	sky.background_color = Color("6c8c95")
	sky.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	sky.ambient_light_color = Color("859fac")
	sky.ambient_light_energy = 0.79
	sky.fog_enabled = true
	sky.fog_mode = Environment.FOG_MODE_DEPTH
	sky.fog_depth_begin = 20.0
	sky.fog_depth_end = 73.0
	sky.fog_depth_curve = 1.15
	sky.fog_light_color = Color("466575")
	sky.fog_sky_affect = 0.0
	var world := WorldEnvironment.new()
	world.environment = sky
	add_child(world)
	add_child(sun)
	sun.rotation_degrees = Vector3(-42,142,0)
	sun.light_color = Color("bdf8ff")
	sun.light_energy = 1.9

	var road := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.subdivide_width = 619
	road.mesh = plane
	road.position = Vector3(120,0,8)
	road.scale = Vector3(155,1,13)
	asphalt.shader = preload("res://view/road.gdshader")
	road.material_override = asphalt
	add_child(road)

	var drops := MultiMesh.new()
	drops.mesh = QuadMesh.new()
	drops.transform_format = MultiMesh.TRANSFORM_3D
	drops.instance_count = 2000
	for i in drops.instance_count:
		var pos := Vector3(rng.randf()*36, rng.randf()*18, rng.randf_range(-4,9))
		var size := Vector3(0.012, rng.randf_range(.15,.55), 1)
		drops.set_instance_transform(i,Transform3D(Basis.from_scale(size),pos))
	shower.multimesh = drops
	shower.custom_aabb = AABB(Vector3(-20,-8,-10),Vector3(310,25,25))
	rain.shader = preload("res://view/rain.gdshader")
	shower.material_override = rain
	add_child(shower)

	block(120,-.37,-29,310,.7,50,"23323e")
	for i in range(-4, 33):
		tower(i*10, -rng.randf_range(24,52))
	for i in range(-1,23):
		var x := 12.0*i
		# Trois rues transversales et quelques vues sur les docks.
		if i not in [0,8,11,14,16,17,18,19,20,21]:
			warehouse(x)
		if i%2 == 0:
			wires(x-3)
		block(x,.04,-3.3,11.98,.14,3.8,STEEL)
		block(x,.12,-1.47,12,.06,.12,"809795")
		for n in 10:
			var width := rng.randf_range(.08,.58)
			block(x+rng.randf_range(-6.,6.),.16,-1.92,width,.09,.16,STEEL)
		if i in [3,6,9,13,15]:
			drums(x+3)
	bridge()
	platform()
	details()
	build_industry()
	street_sign(3,"MAIN ST")
	street_sign(96,"WASHINGTON ST")
	street_sign(201,"ADAMS ST")
	street_sign(242,"ANCHORAGE PL")
	flush()


func tower(x:float,z:float) -> void:
	var h := rng.randf_range(7,28)
	block(x, h/2,z,9,h,11,INK)
	block(x-2,h+.85,z,4,2,6,INK)
	for i in 8:
		for j in 6:
			if rng.randf() < .22:
				block(x-3.8+i*1.1,h-1.6-j*2.7,z+5.51,.46,.74,.05,"b5c8c0")


func warehouse(x:float) -> void:
	var z := -6.0
	var wall = ["36353b","33414d","364447","444145"][rng.randi()%4]
	block(x,7,z-5,11.96,15,10,wall)
	for i in [-5.7,-2.8,0,2.8,5.7]:
		block(x+i,7,z,.46,15,.55,"3a3b3e")
	for level in [5,8,11]:
		block(x,level-.12,z,12,.18,.52,INK)
		for j in range(4):
			var wx := x-4.2 + j*2.8
			var light := rng.randf() < .066
			var tint = ["9bd7d1","ebae73"][rng.randi()%2] if light else "101f29"
			block(wx,level+1,z,1.94,2,.1,tint)
			block(wx,level+.7,z+.12,2,.1,.1,INK)
			block(wx,level+1.6,z+.12,2,.05,.1,INK)
			for offset in [-.46,0,.46]:
				block(wx+offset,level+1,z+.12,.07,2,.08,INK)
			if light:
				haze(self,wx,level+1,z+.15,6,6,tint,.24)

	# Rideaux métalliques, linteaux, montants et tuyaux de descente.
	for j in [-3,3]:
		var color := "232b34" if j < 0 else INK
		block(x+j,2,z+.32,4.35,4,.1,color)
		for i in 15:
			block(x+j,i*.25+.1,z+.39,4.35,.052,.1,"14212c")
		block(x+j,4,z+.4,4.9,.26,1,INK)
		for offset in [-2.18,2.18]:
			block(x+j+offset,2,z+.38,.12,4,.22,STEEL)
	if rng.randf() < .6 and x != 60.:
		block(x-3,3.86,z+.91,1.6,.06,.08,ICE)
		haze(self,x-3,3.84,z+1,6,3,ICE,.38)
		haze(self,x-3,1.87,z+1,4,4,ICE,.12,.43)
	else:
		drums(x-3)
	block(x+.15,5,z+.49,.18,10,.23,"61564d")
	for i in range(4):
		block(x+.15,1+i*2.7,z+.5,.25,.19,.25,INK)
	if int(x/12)%2 == 0 and x not in [48.,60.]:
		# Escaliers de secours en porte-à-faux.
		for floor_y in [5,8]:
			block(x,floor_y,z+1.2,5,.18,2,INK)
			block(x,floor_y+1,z+2,5,.08,.08,STEEL)
			for i in 13:
				block(x-2.4+i*.4,floor_y+.5,z+2,.045,1,.06,STEEL)
		for i in 14:
			block(x+1.8-i*.27,5+i*.22,z+1.25,.27,.11,1,STEEL)
		block(x,6.51,z+1.75,4.84,.18,.18,INK,-.675)


func drums(x:float) -> void:
	for i in range(3):
		var dx := x+.95*i
		var d := rng.randf_range(-4.,-3.)
		block(dx,.78,d,.78,1.3,.8,"424139")
		for y in [.2,.56,1.06,1.38]:
			block(dx,y,d,.82,.08,.84,INK)


func wires(x:float) -> void:
	block(x,4,-3,.18,8,.2,INK)
	for i in [7,7.8]:
		block(x,i,-3,.18,.14,2.6,INK)
	for j in 4:
		var bulge := rng.randf_range(.22,1.1)
		for i in 10:
			var r := (i-4.5)/5.0
			block(x+1.2+i*2.4,6.9+j*.23-bulge*(1.-r*r),-2.8+.45*j,2.47,.032,.04,INK,atan(r*bulge/6))


func street_sign(x:float,nameplate:String) -> void:
	block(x,2,-2.1,.1,4,.12,STEEL)
	var w := .22*nameplate.length()+.6
	block(x,3.45,-2.04,w,.73,.11,"172930")
	block(x,3.45,-1.97,w-.09,.64,.06,"326560")
	letters(self,x,3.45,-1.93,nameplate,ICE,.34)
	block(x,4.05,-2.04,2.10,.48,.11,INK)
	letters(self,x,4.05,-1.97,"WATER ST","95b3b0",.26)


func bridge() -> void:
	# La silhouette du pont entre les façades, son treillis et l'arche.
	for x in [95,126,180,212]:
		for side in [-1,1]:
			block(x+side*4,11,-18,1.8,22,4,STEEL)
			block(x+side*4,21,-18,2.5,2,5,STEEL)
		for i in range(4):
			block(x,1+i*5,-18,9,.9,4,STEEL)
			for side in [-1,1]:
				block(x,3.5+i*5,-17,9.3,.45,1.5,STEEL,side*.54)
	block(170,8.5,-19,220,1,8,INK)
	for i in range(34):
		block(85+i*5,9.7,-15,5.42,.19,.32,STEEL,.33 if i%2 else -.33)
		block(85+i*5,10.6,-15,5.2,.085,.2,STEEL)
	for i in range(17):
		var a := PI*i/16.0
		block(227+cos(a)*15,sin(a)*9,-6,4.5,2.6,8,"535251",a-PI/2)
		block(227+cos(a)*13.84,sin(a)*8,-1.98,2.7,.32,.36,STEEL,a-PI/2)
	for x in [210,244]:
		block(x,4,-7,4.6,10,9,"575758")
	block(227,10.5,-6,41,2,9,STEEL)


func platform() -> void:
	block(47.5,3.85,-1.8,55,.3,5.2,STEEL)
	block(47.5,3.9,.9,55,.08,.06,ICE)
	for x in range(21,75,3):
		block(x,4.58,-1.26,.072,1.16,.08,INK)
		block(x,5.13,-1.26,3,.07,.08,INK)
		if x%6 == 3:
			block(x,1.94,-1,.3,3.9,.3,INK)
			block(x,3.6,-1,.8,.25,.32,STEEL)
			block(x,3.65,-.67,.88,.06,.09,"95c8bf")
	for x in [20,75]:
		var lo := 1.08 if x==75 else 0.0
		for side in [-.39,.39]:
			block(x+side,(4.68+lo)*.5,-.51,.09,4.68-lo,.13,"d39a45")
		for j in 14:
			var h := 4-j*.29
			if h > lo:
				block(x,h,-.51,.7,.07,.1,BRASS)
		letters(self,x,5.43,-.58,"≡",BRASS,.65)
		haze(self,x,3,-.56,3,7,BRASS,.22)


func details() -> void:
	# La chaussée reste libre. Toute cette couche est derrière le plan jouable.
	for x in [0,96,132,168,196]:
		for side in [-1,1]:
			for i in 4:
				var z := -6.0-i*5.
				var u:float = x+side*2.9
				block(u,.04,z,.061,.053,4.9,"a6b0a7")
				block(u+side*1.,3.,z,.14,6,.16,INK)
				block(u+side*1.,6.,z,.58,.21,.23,STEEL)
				if i%2 == 0:
					block(u+side*1.,5.9,z,.54,.11,.22,BRASS)
					haze(self,u+side*1.,5.86,z+.2,3.8,4.,BRASS,.51)
					haze(self,u+side*1.,2.8,z+.1,4.,6.,BRASS,.19,.16)
					haze(self,u+side*1.,.2,z,7.,.64,BRASS,.41)
			for i in 5:
				block(x+side*(1.+i*.93),.05,-6,.43,.061,1.9,"6e797e")
		# Reflets du halo urbain dans l'air humide.
		haze(self,x,1.,-9,23.,12.,"56b4c3",.39)
		block(x,.42,-14,8,.7,1.8,STEEL)
		for j in 8:
			block(x+j-3,.86,-13.1,.39,.11,.2,ORANGE)
	for x in [8,17,38,53,78,101,122,146,153,180,189,205,224,242]:
		block(x,.57,-2.3,.32,.82,.32,RUST)
		block(x,.83,-2.3,.49,.19,.3,RUST)
		block(x,.67,-2.16,.19,.19,.29,STEEL)
		block(x,.98,-2.3,.39,.04,.36,"dc7655")
		block(x,.222,-2.3,.48,.12,.43,INK)
	for x in [5,92,134,170,205]:
		parked_van(x)
	for x in [12,36,60,84,108,144,156,180]:
		letters(self,x+3.,2.44,-5.51,"%02d"%int(x/6+1),"757b70",1.3)
		letters(self,x+3.,1.5,-5.51,"L O A D I N G","a7b29f",.18)
		for i in 5:
			block(x+1.6+i*.71,.73,-5.52,.45,.12,.07,"896251")
	for x in [20,75]:
		block(x,.12,.14,.12,.09,2.1,STEEL)
	block(43.,5.27,-1.7,5.64,1.5,.4,INK)
	letters(self,43.,5.29,-1.47,"EAST RIVER","d3d9bb",.59)
	block(43.,4.7,-1.44,4.9,.07,.07,BRASS)
	# Repère de l'ancienne ligne en cuivre jusqu'à l'extraction.
	for i in 8:
		block(85.+1.4*i,2.26+sin(.46*i)*.15,-3.,1.41,.054,.072,RUST,cos(.46*i)*.046)
	for x in [88,152,188]:
		block(x,1.5,-2.8,1.14,1.92,.17,STEEL)
		block(x,1.51,-2.69,.99,1.83,.07,"794536")
		letters(self,x,2.08,-2.64,"14 / 08","d6cdb1",.18)
		letters(self,x,1.16,-2.64,"20:00","d6cdb1",.2)
		for i in 6:
			block(x-.31+i*.113,1.62,-2.63,.068,.62-i*.043,.051,INK)


func parked_van(x:float) -> void:
	var z := -6.
	block(x,.96,z,2.1,1.38,4.,INK)
	block(x,1.74,z,2.,.96,2.6,STEEL)
	block(x,1.74,z+1.31,1.84,.77,.13,"19343c")
	block(x,1.28,z+1.6,1.96,.14,1.1,STEEL)
	block(x,.52,z+2.,2.08,.22,.21,"404045")
	for side in [-1,1]:
		block(x+.95*side,.36,z+1.2,.36,.71,.64,INK)
		block(x+.72*side,1.,z+2.,.41,.19,.12,"c29a6c")
	for i in 4:
		block(x,.82+i*.11,z+2.01,.71,.044,.09,STEEL)
