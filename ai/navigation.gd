extends RefCounted

const T = preload("res://ai/tuning.gd")
const WEST := 20.0
const EAST := 75.0
const ROOF := 4.0
const DOOR := 33.0
const GATE := 214.0
const CLEARANCE := 0.4
const CATWALK := 218.0

# Trois marches vers le passe-câbles métallique sous l’arche.
static func stair_height(x: float) -> float:
	var d := absf(x-CATWALK)
	if d < .8:
		return .45
	if d < 1.2:
		return .30
	return .15 if d < 1.6 else 0.0


static func crosses(x: float, y: float, barrier: float) -> bool:
	return minf(x, y) < barrier and barrier < maxf(x, y)


static func roof_target(x: float, y: float) -> bool:
	return WEST <= x and x <= EAST and y >= ROOF - 0.1


# Segment horizontal du tablier. Les extrémités sont ouvertes pour les échelles.
static func through_roof(x: float, y: float, tx: float, ty: float) -> bool:
	if not crosses(y, ty, ROOF):
		return false
	var hit := lerpf(x, tx, (ROOF - y) / (ty - y))
	return WEST < hit and hit < EAST


static func through_wall(s: Dictionary, x: float, y: float, tx: float, ty: float) -> bool:
	if s.gate < 3.0 and crosses(x, tx, GATE):
		return true
	if not s.door and crosses(x, tx, DOOR):
		if lerpf(y, ty, (DOOR - x) / (tx - x)) < ROOF:
			return true
	return through_roof(x, y, tx, ty)


static func box_occludes(x: float, y: float, tx: float, ty: float, box: float) -> bool:
	if minf(y, ty) > 1.1 or is_equal_approx(x, tx):
		return false
	var left := maxf(minf(x, tx), box - 0.5)
	var right := minf(maxf(x, tx), box + 0.5)
	if left > right:
		return false
	var edge := left if (ty - y) / (tx - x) > 0 else right
	return lerpf(y, ty, (edge - x) / (tx - x)) <= 1.1


static func solid(s: Dictionary, x: float, y: float, tx: float, ty: float) -> bool:
	if through_wall(s, x, y, tx, ty) or box_occludes(x, y, tx, ty, s.cart):
		return true
	for box in s.blocks:
		if box_occludes(x, y, tx, ty, box):
			return true
	return false


static func reachable_x(s: Dictionary, a: Dictionary, tx: float, high: bool) -> float:
	if high:
		return clampf(tx, WEST, EAST)
	if s.gate < 3.0:
		if a.x < GATE:
			tx = minf(tx, GATE - CLEARANCE)
		else:
			tx = maxf(tx, GATE + CLEARANCE)
	if not s.door and absf(tx - DOOR) < CLEARANCE:
		tx = DOOR + (-CLEARANCE if a.x < DOOR else CLEARANCE)
	return clampf(tx, 0.0, 245.0)


# Plus court chemin sur deux voies superposées. Une porte fermée supprime
# l'arête au sol. Le graphe est recalculé à chaque pas horizontal.
static func next_link(s: Dictionary, a: Dictionary, tx: float, high: bool) -> float:
	if a.high == high:
		if high or s.door or not crosses(a.x, tx, DOOR):
			return tx
		return WEST if a.x < DOOR else EAST
	if not s.door:
		var low_x: float = tx if a.high else a.x
		return WEST if low_x < DOOR else EAST
	var via_west := absf(a.x - WEST) + absf(tx - WEST)
	var via_east := absf(a.x - EAST) + absf(tx - EAST)
	return WEST if via_west < via_east else EAST


static func jump_height(x: float, box: float) -> float:
	# La trajectoire reste au-dessus du bord de la caisse sur toute sa largeur.
	var offset := (x - box) / 1.5
	return maxf(0.0, 1.4 * (1.0 - offset * offset))


static func walk(s: Dictionary, a: Dictionary, waypoint: float, step: float) -> void:
	a.dir = signf(waypoint - a.x)
	a.link = "walk"
	if a.high:
		a.x = move_toward(a.x, waypoint, step)
		return
	if a.y > 0.0:
		step *= T.OBSTACLE
	a.x = move_toward(a.x, waypoint, step)
	a.y = jump_height(a.x, s.cart)
	for box in s.blocks:
		a.y = maxf(a.y, jump_height(a.x, box))
	if a.y > 0.0:
		a.link = "jump"
	elif stair_height(a.x) > 0.:
		a.y = stair_height(a.x)
		a.link = "stairs"
	elif s.door and absf(a.x - DOOR) <= CLEARANCE:
		a.link = "door"


static func climb(a: Dictionary, step: float) -> void:
	var top: bool = a.climb > 0
	var level := ROOF if top else 0.0
	a.link = "ladder"
	a.y = move_toward(a.y, level, step * T.OBSTACLE)
	if a.y == level:
		a.high = top
		a.climb = 0


static func advance(s: Dictionary, a: Dictionary, tx: float, ty: float, step: float) -> void:
	if a.climb:
		climb(a, step)
		return
	var high := roof_target(tx, ty)
	tx = reachable_x(s, a, tx, high)
	var waypoint := next_link(s, a, tx, high)
	if waypoint != a.x:
		walk(s, a, waypoint, step)
	elif high != a.high or tx != waypoint:
		a.climb = -1 if a.high else 1
		climb(a, step)
	else:
		a.link = "idle"
