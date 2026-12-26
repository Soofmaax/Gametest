extends SceneTree
const D = preload("res://game/director.gd")
const STEP := 1./60.
var trace := false
var pilot := preload("res://game/pilot.gd").new()

func route(high: bool,inbound_high: bool,line: String, rain: bool) -> bool:
	pilot.waited.clear()
	var s := D.create()
	s.rain = rain
	var previous := ""
	var roof_seen := [false,false]
	for i in 420*60:
		# Sur A par les toits, le pilote ne reçoit aucune position d’Agent,
		# et ne voit que les objets dans les trois mètres autour du joueur.
		var observed: Dictionary = s
		if line == "A" and high and inbound_high:
			observed = s.duplicate()
			observed.erase("agents")
			observed.objects = s.objects.filter(func(o): return absf(o.x-s.p.x) <= 3.)
			observed.blocks = s.blocks.filter(func(x): return absf(x-s.p.x) <= 3.)
		var c := pilot.drive(observed,inbound_high if s.module else high,line)
		var mode := D.tick(s,c,STEP)
		if s.p.y == 4.:
			roof_seen[int(s.module)] = true
		var states := ""
		for a in s.agents:
			if absf(a.x-s.p.x) < 12:
				states += a.state
		if trace and (i%120==0 or previous != states or c.use):
			print("%.2f    %.1f / %.1f    %s    " % [s.time,s.p.x,s.p.y,s.phase], states)
		previous = states
		s.events.clear()
		if mode == "won":
			print("rain=",rain," door=",s.door," ",line, " high=",high," back=",inbound_high," time=",s.time," return=",s.time-s.entered)
			return s.found.is_empty() and s.line == line and s.module and s.slot == 2 and roof_seen == [high,inbound_high] and (s.door != (high and inbound_high))
		if mode == "caught":
			print("CAPTURE ",line," high=",high," à ",s.p.x, " t=",s.time," ",s.reason)
			return false
	print("TIMEOUT ",s.p)
	return false

func _initialize():
	trace = OS.get_cmdline_user_args().has("trace")
	var ok := true
	for line in ["A","B"]:
		for high in [true,false]:
			for back in [true,false]:
				for wet in [false,true]:
					ok = route(high,back,line,wet) and ok
	quit(0 if ok else 1)
