extends "res://view/kit.gd"

var pack:Node3D
var hips:Node3D
var torso:Node3D
var legs:Array = []
var arms:Array = []
var agent:bool
var flashlight:Node3D
var beam:Node3D
var phase := 0.0
var heading := 1.0
var previous := 0.0
var warning:Node3D
var shadow:Node3D


func build(guard:bool) -> void:
	agent = guard
	hips = pivot(self,0,.92,0)
	torso = pivot(hips,0,0,0)
	var coat := "14202a" if guard else "eca34c"
	var stripe := ORANGE if guard else ICE
	# Parka et épaulettes, col, masque et capuchon.
	box(torso,0,.24,0,.39,.66,.48,coat,-.05,true)
	box(torso,0,.14,0,.35,.32,.38,coat)
	box(torso,-.018,.09,0,.4,.065,.42,INK)
	box(torso,0,.5,0,.41,.19,.43,coat,-.12,true)
	box(torso,.04,.68,0,.34,.39,.327,coat,-.08,true)
	box(torso,.139,.665,0,.22,.266,.273,INK,-.19,true)
	box(torso,.023,.55,0,.369,.117,.354,INK,-.14,true)
	box(torso,.181,.693,0,.14,.036,.242,stripe,-.16)
	box(torso,-.218,.29,0,.142,.365,.37,STEEL,-.09)
	box(torso,-.24,.39,0,.133,.067,.381,stripe,-.09)
	if guard:
		box(torso,.051,.83,0,.42,.099,.36,STEEL,-.03,true)
		box(torso,.178,.8,0,.24,.055,.34,INK)
		box(torso,0,.41,0,.39,.047,.425,ORANGE)
		flashlight = pivot(self,.48,1.26,.24)
		box(flashlight,0,0,0,.23,.09,.11,INK)
		box(flashlight,.11,0,0,.05,.1,.11,ICE)
		haze(flashlight,.11,0,.09,1.4,1.4,ICE,.79)
		beam = pivot(flashlight,0,0,0)
		haze(beam,2.52,-.67,-.11,2.61,5.05,ICE,.27,.026,1.31)
		haze(beam,3.8,-1.23,.04,3.9,.26,ICE,.42)
		warning = pivot(self,0,2,0)
		box(warning,0,.1,0,.064,.24,.064,ORANGE)
		box(warning,0,-.1,0,.074,.074,.074,ORANGE)
		haze(warning,0,0,0,1.2,1.7,ORANGE,.5)
		scale *= 1.06
	else:
		pack = pivot(torso,-.33,.27,0.)
		box(pack,0,0,0,.14,.33,.32,INK)
		for j in 3:
			box(pack,0,j*.09-.09,0,.15,.043,.33,ICE)
		haze(pack,0,0,0,1.4,1.3,ICE,.5)
		# Liserés lumineux du sac et brassard pour situer le Runner.
		box(torso,-.17,.71,.04,.05,.22,.19,BRASS,-.05,true)
		haze(torso,0,.67,-.18,1.94,1.8,"ffc587",.2)
	shadow = box(self,0,.011,0,.93,.018,.492,INK,0,true)
	for side in [-1,1]:
		var thigh := pivot(hips,0,.03,.107*side)
		box(thigh,0,-.216,0,.215,.575,.202,INK,0,true)
		var shin := pivot(thigh,.025,-.455,0)
		box(shin,-.021,-.222,0,.15,.492,.165,"202d37",-.055,true)
		box(shin,.026,-.426,0,.27,.11,.15,INK)
		box(shin,.016,-.461,0,.27,.031,.157,"758188")
		var arm := pivot(torso,0,.475,side*.238)
		box(arm,0,-.17,0,.161,.395,.15,coat,0,true)
		box(arm,0,-.136,0,.153,.049,.153,stripe)
		var elbow := pivot(arm,0,-.306,0)
		box(elbow,0,-.147,0,.151,.338,.118,STEEL,0,true)
		box(elbow,0,-.298,0,.124,.15,.107,INK,0,true)
		legs.append([thigh,shin])
		arms.append([arm,elbow])


func pose(a:Dictionary,t:float,_dt:float) -> void:
	var climbing:bool = a.link=="ladder" if agent else a.climb
	var stealth:bool = not agent and a.crouch
	var moving:bool = a.link!="idle" if agent else absf(a.vx)>.12
	var running:bool = a.state=="chase" if agent else absf(a.vx)>3.
	var jump:bool = a.link=="jump" if agent else absf(a.get("vy",0))>.35
	var stride := minf(.72,absf(a.x-previous))*2.2
	previous = a.x
	if a.dir:
		heading = signf(a.dir)
	rotation.y = PI if heading<0 else 0.
	position = Vector3(a.x,a.y,-.32 if agent else .14)
	if not agent and a.hidden:
		position.z = -.79
		position.y += .14
	var sway := sin(t*3.)*.017
	var height := .92
	if climbing:
		phase = a.y*4.6
	else:
		phase += stride
	if moving:
		height -= absf(sin(phase))*.048
	if stealth:
		height -= .31
	hips.position.y = height
	torso.rotation.z = (-.94 if stealth else (-.34 if running else -.12)) + sway
	torso.position.y = sway
	shadow.visible = not (climbing or jump)
	if agent:
		flashlight.visible = not climbing
		warning.visible = a.state=="chase" or a.gauge>=40
	for i in 2:
		var step := sin(phase+i*PI)
		var lift := maxf(0.,cos(phase+i*PI))
		var thigh := .16 if i else -.13
		var knee := -.17
		var arm := -.11
		var elbow := .43
		if moving:
			thigh = step*(.68 if running else .47)+.25
			knee = -.27 - lift*(1.08 if running else .58)
			arm = -.18-step*(.81 if running else .49)
			elbow = 1.11 if running else .62
		if jump:
			thigh = 1.26 if i else .24
			knee = -1.15
			arm = .71 if i else -.75
		if stealth:
			thigh = 1.02+step*.34
			knee = -1.78
			arm = .9
			elbow = .88
		if not agent and a.get("push",false):
			arm = 1.5
			elbow = .15
		if agent:
			arm = .64 if i else .84
			elbow = .83
		if climbing:
			thigh = step*.55+.68
			knee = -thigh-.18
			arm = 1.94-step*.72
			elbow = .85
		legs[i][0].rotation.z = thigh
		legs[i][1].rotation.z = knee
		arms[i][0].rotation.z = arm
		arms[i][1].rotation.z = elbow


# Le faisceau s'arrête aux barrières fermées comme la perception des Agents.
func trim_beam(s:Dictionary,a:Dictionary) -> void:
	var length := 6.
	if not s.door and a.y < 3.:
		var d:float = (33.-a.x)*heading
		if d>0.:
			length = minf(length,d)
	if s.gate < 3.:
		var d:float = (214.-a.x)*heading
		if d>0.:
			length = minf(length,d)
	beam.scale.x = maxf(.01,(length-.52)/5.48)
