extends SceneTree
const D = preload("res://game/director.gd")
const STEP := 1./60.
var trace := false
var pilot := preload("res://game/pilot.gd").new()

func route(high: bool,inbound_high: bool,line: String) -> bool:
	pilot.waited.clear()
	var s := D.create()
	var previous := ""
	var roof_seen := [false,false]
	for i in 420*60:
		var c := pilot.drive(s,inbound_high if s.module else high,line)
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
			print(roof_seen," door=",s.door," ",line, " high=",high," back=",inbound_high," time=",s.time," return=",s.time-s.entered)
			return s.line == line and s.module and s.slot == 2 and roof_seen == [high,inbound_high] and (s.door != (high and inbound_high))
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
				ok = route(high,back,line) and ok
	quit(0 if ok else 1)
