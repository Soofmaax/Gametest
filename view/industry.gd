extends "res://view/kit.gd"
## Décors de fiction, toujours en retrait du plan de jeu. Aucun de ces
## accessoires ne crée de collision ni de stimulus pour la détection.

var indicators: Array[Node3D] = []
var motors: Array[Node3D] = []
var caller: Node3D
var listener: Node3D
var wrist: Node3D


func build_industry() -> void:
	work_clock(156.)
	neighbors(197.)
	packaging_facade(54.)
	ledge()
	for x in [8.8, 53., 102., 166., 212., 238.]:
		switchboard(x)
	for x in [14., 48., 113., 232.]:
		ventilation(x)
	maintenance_yard()
	tracks(80., 93.)
	tracks(112., 135.)
	for x in [7.,101.,144.,173.,196.,206.]:
		street_drain(x)


func sync_industry(power: bool, clock: float, reduced: bool) -> void:
	# La phase est entièrement dérivée du temps de jeu, pause et reprise comprises.
	for indicator in indicators:
		indicator.visible = power
	for rotor in motors:
		rotor.rotation.z = -clock * (1.0 if reduced else 3.2) if power else 0.
	caller.rotation.z = -.035 + sin(1.7 * clock) * .045
	listener.rotation.z = -.12 + sin(.9 * clock) * .083
	wrist.rotation.z = -.25 + sin(clock * 1.42) * .2


func work_clock(x: float) -> void:
	# Pendule d'atelier imaginaire. Aucune tour réelle n'est déplacée ici.
	var center := Vector3(x, 4.38, -3.1)
	block(x, 4.82, -4.5, .15, .16, 2.98, STEEL)
	block(x, 5.37, -3.9, .12, 1.32, .12, STEEL)
	block(x, 5.93, -4.9, .15, .13, 2.1, STEEL)
	var frame := pivot(self,center.x,center.y,center.z)
	box(frame,0,0,0,1.94,1.94,.39,INK,0,true)
	box(frame,0,0,.13,1.64,1.64,.26,"dacdb8",0,true)
	for j in 12:
		var theta := j*TAU/12
		block(x+.694*sin(theta),center.y+.694*cos(theta),-2.845,
			.061 if j%3==0 else .03,.13,.06,INK,-theta)
	for hand in [Vector2(.58,TAU*11/60), Vector2(.42,TAU*4.18/12)]:
		block(x+.5*hand.x*sin(hand.y),center.y+.5*hand.x*cos(hand.y),-2.795,
			.083,hand.x,.06,INK,-hand.y)
	block(x,center.y,-2.74,.12,.12,.08,BRASS)
	haze(self,x,center.y,-2.67,3.8,3.6,BRASS,.18)


func ventilation(x: float) -> void:
	# Vieille extraction d'air à courroie, grille de protection et conduites.
	block(x,2.,-4.1,2.52,3.78,1.04,"4f6268")
	block(x,2.53,-3.54,2.16,2.16,.11,INK)
	block(x,1.21,-3.52,2.12,.15,.11,STEEL)
	for j in 5:
		block(x,.41+j*.15,-3.54,1.95,.09,.16,STEEL)
	for side in [-1,1]:
		block(x+side*1.38,2.,-4.08,.14,3.92,.17,RUST)
		for y in [.52,1.54,3.4]:
			block(x+side*1.38,y,-4.08,.22,.11,.24,STEEL)
	var rotor := pivot(self,x,2.53,-3.43)
	for angle in [0.,PI/3.,2.*PI/3.]:
		box(rotor,0.,0.,0.,1.89,.23,.09,"72828a",angle,true)
	box(rotor,0.,0.,.04,.42,.42,.16,RUST,0,true)
	motors.append(rotor)
	for i in 9:
		block(x,1.59+i*.235,-3.3,2.11,.055,.058,"38444b")


func switchboard(x: float) -> void:
	block(x,1.25,-2.35,.86,2.16,.54,"394950")
	block(x,1.39,-2.05,.71,1.65,.08,STEEL)
	block(x,2.39,-2.34,1.01,.14,.67,INK)
	block(x,1.52,-2.02,.52,.33,.13,INK)
	block(x,1.09,-2.02,.48,.19,.12,"c78752")
	for j in 5:
		block(x,.59+j*.06,-1.98,.49,.032,.08,INK)
	for side in [-1,1]:
		block(x+side*.23,.32,-2.26,.084,.4,.11,RUST)
		block(x+side*.23,2.59,-2.26,.08,.28,.1,STEEL)
	var panel := pivot(self,x,1.52,-1.94)
	for i in 3:
		box(panel,(i-1)*.134,0.,0.,.08,.12,.08,BRASS)
	box(panel,0,1.02,-.31,.24,.21,.23,BRASS,0,true)
	haze(panel,0.,1.02,-.03,1.66,1.7,BRASS,.61)
	haze(panel,0.,0.,.03,1.11,1.32,BRASS,.34)
	indicators.append(panel)


func maintenance_yard() -> void:
	# Atelier de stockage. Poutrelles en I sanglées et appuis en bois.
	for x in [217.5,223.5,234.5,239.5]:
		for side in [-1,1]:
			block(x+side*1.37,.27,-4.,.35,.29,1.76,"816849")
			block(x+side*1.37,.97,-3.13,.12,1.36,.1,"b46136")
		for i in 4:
			var width := 5.2-i*.47
			var y := .56+i*.29
			block(x,y,-4.,width,.23,.21,STEEL)
			for offset in [-.12,.12]:
				block(x,y+offset,-4.,width,.061,1.57,"768188")
	# Palan suspendu à un chariot roulant sur une poutre de pont.
	block(227.,5.42,-3.9,19.5,.4,.52,STEEL)
	block(227.,5.22,-3.9,19.5,.11,.73,"99613d")
	block(229.,5.19,-3.77,1.75,.65,1.03,"a66c36")
	for side in [-1,1]:
		block(229.+side*.13,3.98,-3.72,.05,2.35,.05,INK)
		box(self,229.+side*.59,5.25,-3.16,.38,.38,.17,INK,0,true)
	block(229.,2.78,-3.72,.43,.47,.47,"bf7f38")
	block(229.,2.4,-3.7,.11,.42,.14,STEEL)
	block(229.14,2.19,-3.7,.32,.11,.14,STEEL,.13)
	block(229.31,2.29,-3.7,.11,.24,.14,STEEL,-.26)
	for i in 5:
		block(228.42+i*.284,5.,-3.21,.12,.23,.05,INK,.52)
	# Panneau de service fictif.
	block(211.,3.46,-1.47,3.51,1.61,.12,INK)
	block(211.,3.97,-1.39,3.37,.39,.06,"e18e49")
	letters(self,211.,3.96,-1.33,"MAINTENANCE",INK,.25)
	letters(self,211.,3.39,-1.33,"STEEL SHOP","b5c6c4",.36)
	letters(self,211.,2.97,-1.33,"NO PUBLIC ACCESS","ddb481",.2)


func packaging_facade(x: float) -> void:
	# La localisation et la marque de cet atelier sont fictives.
	for i in 6:
		var u := x - 5. + 2. * i
		block(u,6.42,-5.51,1.98,3.98,.32,"67423d")
		block(u,6.08,-5.31,1.48,2.4,.15,INK)
		for j in 9:
			var a := PI * j / 8.
			block(u+cos(a)*.74,7.27+sin(a)*.48,-5.28,.29,.26,.24,"9a715d",a-PI/2.)
		for side in [-1,1]:
			block(u+side*.4,6.06,-5.19,.67,2.17,.11,"203341")
		for height in [5.66,6.45]:
			block(u,height,-5.08,1.45,.07,.07,INK)
		block(u,4.92,-5.14,1.63,.18,.55,"83625a")
	block(x,8.48,-5.41,12.,.26,.78,"72554e")
	block(x,6.31,-4.95,6.32,1.47,.14,"333833")
	block(x,6.99,-4.82,6.16,.045,.06,"b19167")
	block(x,5.63,-4.82,6.16,.045,.06,"b19167")
	letters(self,x,6.44,-4.78,"P A P E R    B O X E S","dbb789",.43)
	letters(self,x,5.98,-4.78,"FOLDING   •   PRINTING","cfba9f",.2)


func portable_radio(x: float, y: float, z: float) -> void:
	block(x,y+.22,z,.79,.43,.22,"73644e")
	block(x,y+.22,z+.129,.72,.35,.04,INK)
	for i in 5:
		block(x-.105,y+.09+i*.067,z+.161,.4,.026,.034,"818681")
	block(x+.216,y+.31,z+.155,.185,.092,.04,BRASS)
	for i in [-1,1]:
		box(self,x+.211+i*.068,y+.144,z+.167,.105,.105,.067,"9ca2a3",0,true)
		block(x+.29*i,y+.53,z,.04,.22,.05,STEEL)
	block(x,y+.64,z,.61,.056,.055,STEEL)
	block(x-.527,y+.8,z,.024,.91,.029,"b4b1a3",.39)


func seated(x: float, side: int, phone: bool) -> Node3D:
	var chair := pivot(self,x,.69,-3.)
	chair.rotation.y = PI if side==-1 else 0.
	var coat := "9f583f" if phone else "526b66"
	var skin := "b67d56" if phone else "e1ae84"
	for i in [-1,1]:
		# Chaises pliantes et appui des pieds.
		box(chair,0.,-.25,i*.225,.04,.75,.05,STEEL,i*.71)
		box(chair,.17,.092,i*.105,.58,.21,.21,INK,.065,true)
		box(chair,.44,-.202,i*.105,.16,.56,.165,STEEL,.1,true)
		box(chair,.53,-.464,i*.105,.29,.14,.18,INK,0,true)
	box(chair,-.25,.25,0,.07,.55,.49,"66544a")
	box(chair,0,0,0,.54,.07,.5,"725848")
	var torso := pivot(chair,0.,.12,0.)
	box(torso,0,.28,0,.39,.69,.45,coat,0,true)
	box(torso,.025,.59,0,.19,.16,.19,skin)
	box(torso,.062,.77,0,.33,.396,.346,skin,-.17,true)
	box(torso,.006,.875,0,.399,.251,.38,INK,-.11,true)
	box(torso,.225,.745,0,.059,.06,.051,skin,0,true)
	if not phone:
		box(torso,-.144,.811,0,.253,.25,.31,INK,0,true)
	for j in [-1,1]:
		box(torso,.07,.36,j*.214,.149,.335,.167,coat,.39,true)
		var lower := pivot(torso,.133,.244,j*.214)
		if phone and j==1:
			lower.rotation.z = 1.21
			box(lower,.255,.087,0,.49,.088,.09,INK)
			for d in [-1,1]:
				box(lower,.26+d*.183,.11,0,.124,.144,.14,"ad9c84",0,true)
		elif not phone and j==-1:
			wrist = lower
		else:
			lower.rotation.z = -.37
		box(lower,.171,0,0,.38,.131,.143,skin,0,true)
		box(lower,.37,.025,0,.125,.11,.14,skin,.3,true)
	return torso


func neighbors(x: float) -> void:
	caller = seated(x-1.42,1,true)
	listener = seated(x+1.41,-1,false)
	block(x,.85,-3.,1.98,.1,.76,"865f47")
	for i in [-1,1]:
		block(x+i*.79,.509,-3.,.095,.7,.56,STEEL)
	portable_radio(x+.521,.9,-3.)
	# Poste fixe et spirale du combiné.
	block(x-.555,.984,-2.91,.54,.179,.31,"bfb49a")
	for i in 4:
		block(x-.698+.097*i,.982,-2.74,.061,.061,.026,INK)
	for i in 20:
		var u := i/19.
		block(x-.77-.37*u+.013*cos(i*PI),1.+.27*u-.57*sin(PI*u),-2.71,
			.039,.109,.04,"968880",.47*cos(PI*u))
	block(x,.994,-3.04,.288,.175,.21,INK)
	block(x,1.29,-3.04,.215,.426,.21,"ffd7a3")
	block(x,1.537,-3.04,.29,.082,.26,BRASS)
	haze(self,x,1.22,-2.76,3.8,3.1,"ffad55",.56)
	haze(self,x,1.4,-3.77,6.1,4.7,"ffb067",.34)
	# Éclairage très local, hors du couloir d'infiltration.
	var light := OmniLight3D.new()
	add_child(light)
	light.position = Vector3(x,1.4,-2.5)
	light.light_color = Color("ffc582")
	light.light_energy = 2.
	light.omni_range = 1.96


func ledge() -> void:
	block(119.,.49,-2.6,1.6,.78,.62,"435358")
	block(119.,.9,-2.6,1.72,.09,.7,"8c8173")
	portable_radio(119.,.96,-2.6)


func tracks(west: float, east: float) -> void:
	# Rails affleurant le sol. Les objets jouables et la trajectoire sont inchangés.
	var mid := (east + west)*.5
	for z in [1.73,3.17]:
		block(mid,.005,z,east-west,.04,.32,INK)
		block(mid,.021,z,east-west,.023,.163,"86766d")
		block(mid,.032,z-.026,east-west,.014,.084,"b0b7ad")
		for i in range(int(west),int(east),2):
			block(i+.26,.035,z,.18,.027,.41,"453b34")
			block(i+.26,.045,z,.18,.017,.127,"9e8e7d")


func street_drain(x: float) -> void:
	block(x,.011,3.8,1.48,.03,.87,INK)
	for i in 12:
		block(x-.66+i*.12,.028,3.8,.047,.03,.77,"415159")
	for edge in [-.42,.42]:
		block(x,.029,3.8+edge,1.48,.03,.044,"736755")
