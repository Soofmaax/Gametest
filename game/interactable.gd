extends RefCounted

const Archives = preload("res://game/archives.gd")
const Street = preload("res://game/water_street.gd")
const Player = preload("res://game/player.gd")
const Nav = preload("res://ai/navigation.gd")
const NoiseBus = preload("res://game/noise_bus.gd")

const ACTIONS := {
	"exit":"Sortir du renfoncement", "hide":"Se cacher", "can":"Prendre la canette",
	"throw":"Lancer la canette", "module":"Prendre le module", "door":"Forcer la porte",
	"cart":"Pousser le chariot sous l’échelle", "A":"Décrocher  ·  Ligne A", "B":"Décrocher  ·  Ligne B"
}

static func choice(s: Dictionary) -> String:
	var p: Dictionary = s.p
	if p.hidden:
		return "exit"
	if not p.ground or p.push or p.climb:
		return ""
	if p.y == 0:
		if s.phase in ["A","B"] and Street.near(s,s.phase,1.55):
			return s.phase
		if not s.module and Street.near(s,"module",1.55):
			return "module"
		if not s.door and absf(p.x-Nav.DOOR) < 1.65:
			return "door"
		if s.cart > Street.CART_STOP and p.x > s.cart and p.x-s.cart <= 1.6:
			return "cart"
		var niche := Street.near(s,"hide",1.1)
		if niche and not (s.module and niche.x == 163.):
			return "hide"
		var can := Street.near(s,"can",1.2)
		if not p.can and can and can.active:
			return "can"
		if not p.can:
			var id := Archives.nearby(s)
			if id: return id
	return "throw" if p.can else ""

static func apply(s: Dictionary, action: String) -> void:
	var p: Dictionary = s.p
	if Archives.NOTES.has(action):
		Archives.discover(s,action)
		return
	match action:
		"hide":
			p.x = Street.near(s,"hide",1.1).x
			p.vx = 0.
			p.hidden = true
		"exit":
			p.hidden = false
		"can":
			Street.near(s,"can",1.2).active = false
			p.can = true
			s.events.append("pickup")
		"throw":
			p.can = false
			var x := clampf(p.x + p.dir*8.,0.,245.)
			if not s.door and p.y < Nav.ROOF:
				x = Player.wall(p.x,x,Nav.DOOR,.3)
			if s.gate < 3.:
				x = minf(x,Nav.GATE-.3)
			s.toss = {"from":p.x,"to":x,"y":p.y+1.25,"t":0.}
		"door":
			s.door = true
			NoiseBus.emit(s,"door",Nav.DOOR,0.,2)
		"cart":
			p.push = true
			p.stride = 0.
		"module":
			Street.near(s,"module",1.55).active = false
			s.module = true
			s.events.append("pickup")

static func projectile(s: Dictionary, dt: float) -> void:
	if s.toss.is_empty():
		return
	s.toss.t += dt
	if s.toss.t >= .65:
		var x: float = s.toss.to
		var y := 4. if s.toss.y > 4 and x >= 20 and x <= 75 else 0.
		s.can_x = x
		NoiseBus.emit(s,"can",x,y,3)
		s.toss = {}

static func hint(s: Dictionary) -> String:
	var p: Dictionary = s.p
	var action := choice(s)
	if Archives.NOTES.has(action):
		return "[use]   "+Archives.NOTES[action].action+"   ·   Indice facultatif"
	if action and action != "throw":
		return "[use]   " + ACTIONS[action]
	if p.push:
		return "Chariot  ·  Attention au bruit"
	if p.climb:
		return ""
	if p.ground:
		if p.y == 0. and p.x >= Nav.EAST and Player.ladder(s) == Nav.EAST and p.dir > 0:
			return "[jump]   Franchir le chariot      [up]   Grimper"
		if Player.ladder(s) >= 0:
			return "[down]   Descendre" if p.y >= 4 else "[jump]   Grimper"
		if p.y == 0:
			for x in s.blocks:
				if absf(x-p.x) < 3.1:
					return "[jump]   Franchir la caisse"
			if absf(p.x-s.cart) < 2.:
				return "[jump]   Franchir le chariot"
			if absf(p.x-75.) < 1.5 and s.cart > Street.CART_STOP:
				return "Échelle trop haute  ·  Chariot à droite"
			if s.module and absf(p.x-163.) < 2.:
				return "Renfoncement éclairé  ·  À découvert"
			if absf(p.x-Nav.GATE) < 2. and s.gate < 3.:
				return "Ouverture en cours…" if s.phase == "B" else "Grille verrouillée"
			if Street.near(s,"A",1.8):
				return "Ligne A  ·  Hors service"
	if action == "throw":
		return "[use]   Lancer la canette  " + ("←" if p.dir < 0 else "→")
	if not s.module:
		if p.x >= 196. and p.x < 204.:
			return "[left]  [right]   Marcher      [run]   Courir"
		if p.x < 196 and p.x > 187:
			return "[crouch]   Avancer discrètement"
		if Street.near(s,"glass",3.):
			return "Verre brisé  ·  Passage bruyant"
	if p.x > 20 and p.x < 75 and p.y == 0 and not s.seen_water:
		return "Quai inondé  ·  Progression ralentie"
	return ""
