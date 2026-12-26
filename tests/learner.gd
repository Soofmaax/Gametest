extends RefCounted

const D = preload("res://game/director.gd")

# Conduite par les commandes du joueur. Attendre la consigne à chaque étape.
func drive(s: Dictionary) -> Dictionary:
	var c := D.IDLE.duplicate()
	var l: Dictionary = s.lesson
	var delay := 2.2
	if l.step == 10:
		delay = 0.4 # Se cacher avant le passage de la patrouille.
	elif l.step in [7,9]:
		delay = 3.2 if l.action == "use" else 1.9
	if l.elapsed < delay:
		return c
	for action in l.action.split("+"):
		match action:
			"left": c.axis = -1.
			"right": c.axis = 1.
			"jump", "use", "crouch", "run": c[action] = true
	return c
