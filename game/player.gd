extends RefCounted

const Nav = preload("res://ai/navigation.gd")
const Street = preload("res://game/water_street.gd")
const NoiseBus = preload("res://game/noise_bus.gd")
const WALK := 2.5
const RUN := 5.0
const SNEAK := 1.5
const ACCEL := 32.0
const GRAVITY := 20.
const JUMP := 7.8
const HEIGHT := 1.1
const EDGE := 0.76
const CLIMB := 2.1
const COVER_SPEED := 1.7

static func create() -> Dictionary:
	return {"x":201., "y":0., "dir":-1, "vx":0., "vy":0., "ground":true,
		"climb":false, "to":0., "hidden":false, "crouch":false, "can":false,
		"stride":0., "grace":0., "buffer":0., "push":false, "top":0.}

static func ladder(s: Dictionary) -> float:
	var p: Dictionary = s.p
	if absf(p.x-Nav.WEST) < 1.15:
		return Nav.WEST
	var reach := 2.2 if p.y == HEIGHT else 1.2
	if absf(p.x-Nav.EAST) < reach and (p.y >= Nav.ROOF or s.cart <= Street.CART_STOP):
		return Nav.EAST
	return -1.

static func climb(s: Dictionary, dt: float) -> void:
	var p: Dictionary = s.p
	p.y = move_toward(p.y, p.to, dt*CLIMB)
	p.stride -= dt
	if p.stride <= 0:
		NoiseBus.emit(s,"metal",p.x,p.y)
		p.stride = .6
	if p.y == p.to:
		p.climb = false
		p.ground = true
		p.top = p.y

static func move_cart(s: Dictionary, dt: float) -> void:
	var p: Dictionary = s.p
	s.cart = move_toward(s.cart, Street.CART_STOP, 1.25*dt)
	p.x = s.cart + EDGE
	p.dir = -1
	p.vx = -1.25
	p.stride -= dt
	if p.stride <= 0:
		NoiseBus.emit(s,"cart",p.x,0.,2)
		p.stride = .7
	if s.cart == Street.CART_STOP:
		p.push = false
		p.vx = 0.

static func wall(old: float, x: float, center: float, gap: float) -> float:
	if old < center:
		return minf(x, center-gap)
	return maxf(x, center+gap)

static func horizontal(s: Dictionary, dt: float) -> void:
	var p: Dictionary = s.p
	var x := clampf(p.x + p.vx*dt, 0., 245.)
	if s.gate < 3.:
		x = minf(x, Nav.GATE - Nav.CLEARANCE)
	if not s.door and p.y < Nav.ROOF:
		x = wall(p.x,x,Nav.DOOR,Nav.CLEARANCE)
	if p.y < HEIGHT:
		for box in s.blocks:
			x = wall(p.x, x, box, EDGE)
		x = wall(p.x, x, s.cart, EDGE)
	if x == p.x:
		p.vx = 0.
	p.x = x

static func vertical(s: Dictionary, dt: float) -> void:
	var p: Dictionary = s.p
	var floor_y := Nav.stair_height(p.x)
	var above: bool = p.x >= Nav.WEST and p.x <= Nav.EAST
	if above and p.y >= Nav.ROOF:
		floor_y = Nav.ROOF
	for x in s.blocks:
		if absf(p.x-x) < EDGE-0.00001:
			floor_y = maxf(floor_y,HEIGHT)
	if absf(p.x-s.cart) < EDGE-0.00001:
		floor_y = maxf(floor_y,HEIGHT)
	p.vy -= GRAVITY*dt
	var y: float = p.y + p.vy*dt
	if above and p.y < Nav.ROOF and y > 2.25 and p.vy > 0.:
		y = 2.25
		p.vy = 0.
	if y <= floor_y or (p.ground and p.y-floor_y < .16):
		if not p.ground and p.top-floor_y > 0.65:
			NoiseBus.emit(s,"box" if floor_y == HEIGHT else "land",p.x,floor_y,2)
		p.top = floor_y
		p.ground = true
		p.vy = 0.
		p.y = floor_y
	else:
		p.y = y
		p.top = maxf(y,p.top)
		p.ground = false

static func footsteps(s: Dictionary, dt: float) -> void:
	var p: Dictionary = s.p
	p.stride -= absf(p.vx)*dt
	if not p.ground or p.stride > 0. or not p.vx:
		return
	p.stride = 1.3 if absf(p.vx) > WALK else .94
	for surface in ["metal","glass"]:
		if Street.near(s,surface,Street.SURFACE_RADIUS):
			NoiseBus.emit(s,surface,p.x,p.y,2)
			return
	var cue := "run" if absf(p.vx) > WALK else "step"
	NoiseBus.emit(s,"quiet" if p.crouch else cue,p.x,p.y)

static func tick(s: Dictionary, c: Dictionary, dt: float) -> void:
	var p: Dictionary = s.p
	if p.hidden:
		return
	if p.push:
		move_cart(s, dt)
		return
	if p.climb:
		climb(s,dt)
		return
	var at := ladder(s)
	var vault: bool = at == Nav.EAST and p.x >= at and c.axis > 0 and p.y == 0.
	var ascend: bool = p.y < Nav.ROOF and ((c.jump and not vault) or c.up)
	if at >= 0 and p.ground and (ascend or (p.y >= Nav.ROOF and c.down)):
		p.x = at
		p.climb = true
		p.to = Nav.ROOF if ascend else 0.
		p.ground = false
		p.crouch = false
		p.vy = 0.
		p.vx = 0.
		p.buffer = 0.
		p.grace = 0.
		climb(s,dt)
		return
	if c.axis:
		p.dir = int(signf(c.axis))
	p.crouch = c.crouch and p.ground
	var speed := SNEAK if p.crouch else (RUN if c.run else WALK)
	# Sol inondé : le passage couvert impose d'avancer à gué.
	if p.x > Nav.WEST and p.x < Nav.EAST and p.y < Nav.ROOF:
		speed = minf(speed,COVER_SPEED)
	p.vx = move_toward(p.vx, speed*c.axis, dt*ACCEL)
	p.buffer = .14 if c.jump else maxf(0,p.buffer-dt)
	p.grace = .09 if p.ground else maxf(0,p.grace-dt)
	if p.buffer and p.grace:
		p.vy = JUMP
		p.crouch = false
		p.ground = false
		p.grace = 0.
		p.buffer = 0.
		s.events.append("jump")
	horizontal(s,dt)
	vertical(s,dt)
	footsteps(s,dt)
