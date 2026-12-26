extends RefCounted

const Brain = preload("res://ai/brain.gd")
const RADII := {"quiet":1., "step":3., "run":8., "land":6., "metal":10.,
	"glass":10., "door":11., "cart":12., "can":14., "box":12.}

static func emit(s: Dictionary, cue: String, x: float, y: float, priority := 1) -> void:
	var radius: float = RADII[cue]
	s.noise = maxf(radius, s.noise)
	s.events.append({"box":"cart","quiet":"step"}.get(cue,cue))
	Brain.hear(s, x, y, radius, priority)
