extends RefCounted

const Nav = preload("res://ai/navigation.gd")
# Repère de jeu, en mètres. L'origine est à l'ouest, le regard vers Brooklyn.
const MAIN := 6.0
const COURT := 97.0
const ARCH := 240.0
const BLOCKS := [12.,45.,67.,87.,118.,150.,184.,227.]
const CART_STOP := 77.0
const LAMP_RADIUS := 4.5
const SURFACE_RADIUS := 1.6
const WARNING := 2.0

static func objects() -> Array:
	var result := []
	var layout := {
		"A": [COURT], "B": [ARCH], "module": [MAIN],
		"hide": [16.,40.,61.,83.,109.,128.,142.,163.,177.,208.,222.,235.],
		"can": [28.,72.,92.,115.,145.,173.,204.],
		"glass": [39.,99.,138.,157.],
		"metal": [31.,120.,192.,218.,231.],
		"lamp": [10.,27.,55.,91.,105.,137.,163.,192.,219.,238.],
	}
	for kind in layout:
		var positions: Array = layout[kind]
		for x in positions:
			var lit: bool = x in [91.,105.,137.,192.]
			result.append({"kind":kind, "x":x, "y":0., "warning":false,
				"active": lit if kind == "lamp" else kind not in ["A","B"]})
	for x in [24.,37.,50.,63.,71.]:
		result.append({"kind":"metal","x":x,"y":4.,"active":true})
	return result

static func near(s: Dictionary, kind: String, radius: float) -> Dictionary:
	for item in s.objects:
		if item.kind == kind and absf(item.x - s.p.x) <= radius and absf(item.y - s.p.y) < 0.6:
			return item
	return {}

static func illuminate(s: Dictionary, dt: float) -> void:
	var p: Dictionary = s.p
	# La chaussée reste en pénombre. Le couvert du quai est noir.
	s.light = 0. if p.x > 20 and p.x < 75 and p.y < 3 else 0.5
	if p.y >= 4:
		s.light = 1.
	for item in s.objects:
		if item.kind != "lamp":
			continue
		var distance := absf(item.x - p.x)
		if not item.active and s.module:
			if not item.warning:
				item.warning = true
				item.delay = WARNING
				if distance < 14:
					s.events.append("buzz")
			item.delay = maxf(0, item.delay - dt)
			if not item.delay:
				item.warning = false
				item.active = true
		if item.active and distance <= LAMP_RADIUS:
			s.light = 1.
	# La torche ne traverse pas le tablier, les caisses ou les portes.
	for a in s.agents:
		var d: float = (p.x-a.x)*a.dir
		if d >= 0 and d <= 6.0 and absf(p.y-a.y) < 1.5 and a.state != "disabled":
			if Nav.solid(s, a.x, a.y+1.5, p.x, p.y+(.75 if p.crouch else 1.4)):
				continue
			s.light = 1.
	if p.hidden:
		s.light = 0.
