extends SceneTree
## Parcours en simulation à 60 Hz. Aucun état de jeu modifié par le pilote.
const Learner = preload("res://tests/learner.gd")
const Pilot = preload("res://game/pilot.gd")
const D = Pilot.D
const DT := 1. / 60.


func safe_tick(s: Dictionary, controls: Dictionary) -> bool:
	var mode := D.tick(s,controls,DT)
	return (mode == "play" and s.slot == 0 and s.phase == "out" and s.timer == 0.
		and not s.alert and s.reason == "" and not s.module and s.gate == 0.)


func interruption(s: Dictionary) -> bool:
	# La réouverture de la sauvegarde doit notamment conserver l'impact
	# d'une canette en vol et permettre de quitter l'exercice à toute étape.
	var resume: Dictionary = bytes_to_var(var_to_bytes(s))
	if resume != s:
		return false
	D.Tutorial.skip(resume)
	var fresh := D.create()
	fresh.rain = s.rain
	fresh.lesson = {}
	return resume == fresh


func detour(s: Dictionary, seen: Dictionary) -> bool:
	var step: int = s.lesson.step
	# Aller à contre-sens, s'immobiliser, revenir. Dépasser la canette
	# et l'abri dans les deux sens avant de suivre les instructions.
	var moves := [1.,0.]
	if step in [8,10]:
		moves = [1.,-1.,1.,0.]
	for axis in moves:
		var c := D.IDLE.duplicate()
		c.axis = axis
		c.run = step in [8,10]
		if step == 9:
			# Une tentative de lancer sur le mauvais côté ne perd rien.
			c.axis = -1.
			c.use = true
		var duration := 75 if axis == 0. and step >= 6 else 3
		for i in duration * 60:
			if not safe_tick(s,c) or not s.lesson or s.lesson.step != step:
				return false
			if step == 9 and not s.p.can:
				return false
			for event in s.events:
				seen[event] = true
			s.events.clear()
	return true


func walkthrough(rain: bool, slow: bool) -> Dictionary:
	var s := D.create()
	s.rain = rain
	var learner := Learner.new()
	D.Tutorial.start(s)
	var old := 0
	var seen := {}
	var obstacle := false
	var sprint := false
	for frame in 6000:
		if old != s.lesson.step:
			if s.lesson.step != old+1 or not interruption(s):
				printerr("Reprise ou abandon impossible à l'étape ",s.lesson.step)
				return {}
			old = s.lesson.step
			if slow and not detour(s,seen):
				printerr("Interruption pénalisante à l'étape ",old)
				return {}
		if old <= 6 and not s.agents.is_empty():
			return {}
		if not safe_tick(s,learner.drive(s)):
			return {}
		if absf(s.p.x-199.5) <= 1.0:
			if not s.p.crouch:
				return {}
			obstacle = true
		if old == 4 and s.light == 1. and s.p.vx < -4.9:
			sprint = true
		for event in s.events:
			seen[event] = true
		s.events.clear()
		if not s.lesson:
			for cue in ["step","jump","land","run","buzz","metal","pickup","can","checkpoint"]:
				if not seen.has(cue):
					printerr("Effet absent ",cue)
					return {}
			if not obstacle or not sprint or old != 10 or s.agents.size() != 2:
				return {}
			var guard: Dictionary = s.agents[0]
			if guard.state != "investigate" or guard.x < 180. or guard.dir != 1:
				return {}
			if not s.p.hidden or s.p.x != 177. or s.p.can or not s.toss.is_empty():
				return {}
			if s.objects != D.create().objects or s.blocks != D.Street.BLOCKS:
				return {}
			if s.radio != "handoff" or s.time != 0. or s.rain != rain:
				return {}
			print("OK · 10 étapes, abandons, patrouille et diversion · pluie=",rain," détours=",slow)
			return s
	printerr("Blocage à l'étape ",s.lesson.step," · ",s.p)
	return {}


func continue_mission(state: Dictionary, high: bool, line: String) -> bool:
	var s := state.duplicate(true)
	var pilot := Pilot.new()
	pilot.waited["177out"] = 0. # Sortir de l'abri pendant l'enquête.
	for frame in 420 * 60:
		var mode := D.tick(s,pilot.drive(s,high,line),DT)
		s.events.clear()
		if mode == "won":
			return s.line == line and s.module
		if mode == "caught":
			printerr("Capture à ",s.p.x," · ",s.reason)
			return false
	return false


func _initialize():
	for rain in [false,true]:
		var s := walkthrough(rain,false)
		if not s or not walkthrough(rain,true):
			quit(1)
			return
		for high in [true,false]:
			for line in ["A","B"]:
				if not continue_mission(s,high,line):
					quit(1)
					return
				print("OK après l'initiation · ",line," toit=",high," pluie=",rain)
	quit()
