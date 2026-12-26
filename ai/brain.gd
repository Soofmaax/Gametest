extends RefCounted

const T = preload("res://ai/tuning.gd")
const Nav = preload("res://ai/navigation.gd")


# État autonome, sérialisable tel quel dans le checkpoint.
static func create(x: float, left: float, right: float, dir: int) -> Dictionary:
	return {
		"x": x, "y": 0.0, "dir": dir, "patrol_dir": dir, "left": left, "right": right,
		"state": "patrol", "link": "idle", "high": false, "climb": 0,
		"gauge": 0.0, "lost": 0.0, "search": 0.0, "alert": 0.0,
		"last_x": x, "last_y": 0.0, "last_dir": dir, "contact": 0.0,
		"priority": -1, "listen": 0.0, "sound_x": x, "sound_y": 0.0,
		"stuck": 0.0, "last_stimulus": "", "visible": false,
	}


static func hear(s: Dictionary, x: float, y: float, radius: float, priority: int) -> void:
	for a in s.agents:
		if a.state in ["disabled", "chase", "search"] or a.priority > priority:
			continue
		var reach: float = radius * (T.RAIN if s.get("rain",true) else T.DRY)
		if Nav.through_wall(s, a.x, a.y + 1.5, x, y + 0.1):
			reach *= T.WALL
		var delta := Vector2(a.x - x, a.y - y)
		if delta.length_squared() <= reach * reach:
			a.sound_x = x
			a.sound_y = y
			a.priority = priority
			a.listen = 2.0 + delta.length() / T.INVESTIGATE


# Vitesse d'accumulation, nulle en dehors du cône et dans les couverts.
static func sight(s: Dictionary, a: Dictionary) -> float:
	var p: Dictionary = s.p
	if p.hidden:
		return 0.0
	var forward: float = (p.x - a.x) * a.dir
	var dy: float = p.y - a.y
	var dist := Vector2(forward, dy).length()
	if dist > T.RANGE or absf(dy) > forward * tan(deg_to_rad(T.HALF_ANGLE)):
		return 0.0
	if s.light <= 0.0 and dist >= T.NIGHT_RANGE:
		return 0.0
	if Nav.solid(s, a.x, a.y + 1.5, p.x, p.y + (0.75 if p.crouch else 1.4)):
		return 0.0
	var rate := T.NEAR_RATE if dist < T.NEAR else T.FAR_RATE
	rate *= 1.0 if s.light >= 1.0 else 0.5
	if p.crouch:
		rate *= T.CROUCH
	# Brume de chaleur fictive, compensée dès que l’Agent est en alerte.
	var visibility := 1.0 if s.get("rain",true) else T.HAZE
	return rate * (1.25 if a.alert > 0 else visibility)


static func detect(s: Dictionary, a: Dictionary, dt: float) -> void:
	# En poursuite, un heurt permet de se retourner même si le joueur
	# vient de croiser le plan du regard entre deux pas de simulation.
	if a.contact > 0.0 and touching(s, a) and (s.p.x - a.x) * a.dir < 0:
		a.dir *= -1
	var rate := sight(s, a)
	a.visible = rate > 0.0
	a.alert = maxf(0.0, a.alert - dt)
	if a.visible:
		a.last_x = s.p.x
		a.last_y = s.p.y
		a.last_dir = a.dir
		a.lost = 0.0
		a.gauge = minf(T.DETECT, a.gauge + rate * dt)
		if a.gauge >= T.DETECT and a.state != "chase":
			if a.listen > 0:
				a.last_stimulus = "Bruit suivi d’un contact visuel"
			elif s.light <= 0:
				a.last_stimulus = "Trop près dans l’ombre"
			elif s.light >= 1:
				a.last_stimulus = "Repéré en pleine lumière"
			else:
				a.last_stimulus = "Repéré dans la pénombre"
			a.state = "chase"
			a.search = 0.0
			a.listen = 0.0
	else:
		a.gauge = maxf(0.0, a.gauge - T.DECAY * dt)
		a.lost += dt


static func decide(a: Dictionary, dt: float) -> void:
	a.listen = maxf(0.0, a.listen - dt)
	if not a.listen:
		a.priority = -1
	if a.state == "chase":
		if a.lost + 0.000001 < T.LOSE_TIME:
			return
		a.search = T.SEARCH_TIME
	elif a.search > 0.0:
		a.search = maxf(0.0, a.search - dt)
		if a.search < 0.000001:
			a.alert = T.VIGILANCE
			a.search = 0.0
	if a.search > 0.0:
		a.state = "search"
	elif a.listen > 0.0:
		a.state = "investigate"
	elif a.gauge >= T.ALERT:
		a.state = "suspicion"
	else:
		a.state = "patrol"


static func move_agent(s: Dictionary, a: Dictionary, dt: float) -> void:
	# La navigation ne reçoit que des positions déjà perçues.
	var tx: float = a.last_x
	var ty: float = a.last_y
	var speed := T.INVESTIGATE
	match a.state:
		"chase":
			speed = T.CHASE
		"search":
			if a.search <= T.SEARCH_TIME / 3.0:
				tx -= a.last_dir * 4.0
			elif a.search <= T.SEARCH_TIME * 2.0 / 3.0:
				tx += a.last_dir * 4.0
		"investigate":
			tx = a.sound_x
			ty = a.sound_y
		"suspicion":
			speed = T.WALK
		"patrol":
			speed = T.WALK
			if a.x >= a.right:
				a.patrol_dir = -1
			elif a.x <= a.left:
				a.patrol_dir = 1
			tx = a.right if a.patrol_dir > 0 else a.left
			ty = 0.0

	var previous := Vector2(a.x, a.y)
	Nav.advance(s, a, tx, ty, speed * dt)
	# Quand un itinéraire est condamné (grille), reprendre la ronde.
	if previous == Vector2(a.x, a.y) and absf(a.x - tx) > 0.1:
		a.stuck += dt
		if a.stuck + 0.000001 >= 3.0:
			a.stuck = 0.0
			a.listen = 0.0
			a.patrol_dir *= -1
			a.last_x = a.x
			a.last_y = a.y
	else:
		a.stuck = 0.0


static func touching(s: Dictionary, a: Dictionary) -> bool:
	var p: Dictionary = s.p
	return (a.state == "chase" and not p.hidden
		and Vector2(p.x - a.x, p.y - a.y).length() < T.CAPTURE_RADIUS
		and not Nav.solid(s, a.x, a.y + 0.8, p.x, p.y + 0.8))


static func tick(s: Dictionary, dt: float) -> bool:
	var captured := false
	for a in s.agents:
		if a.state == "disabled":
			a.contact = 0.0
			a.visible = false
			continue
		detect(s, a, dt)
		decide(a, dt)
		move_agent(s, a, dt)
		a.contact = a.contact + dt if touching(s, a) else 0.0
		if a.contact + 0.000001 >= T.CONTACT_TIME:
			captured = true
	return captured
