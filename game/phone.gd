extends RefCounted

const LIMIT := 65.
const OPEN_TIME := 3.
const RING_INTERVAL := 7.

static func switch(s: Dictionary, line: String) -> void:
	s.phase = line
	s.ring_in = 0.
	for obj in s.objects:
		if obj.kind in ["A","B"]:
			obj.active = obj.kind == line
	if line == "B":
		s.events.append("gate")
	if line == "A":
		s.timer = LIMIT

static func tick(s: Dictionary, dt: float) -> void:
	if s.phase == "A":
		s.timer = maxf(0.,s.timer-dt)
		if s.timer < .000001:
			s.timer = 0.
			switch(s,"B")
	elif s.phase == "B":
		s.gate = minf(OPEN_TIME,s.gate+dt)
		if s.gate > OPEN_TIME-.000001:
			s.gate = OPEN_TIME
	if s.phase in ["A","B"]:
		s.ring_in -= dt
		if s.ring_in <= 0.:
			s.events.append("ring")
			s.ring_in = RING_INTERVAL
