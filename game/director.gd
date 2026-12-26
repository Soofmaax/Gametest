extends RefCounted

const Player = preload("res://game/player.gd")
const Brain = preload("res://ai/brain.gd")
const Street = preload("res://game/water_street.gd")
const Interactable = preload("res://game/interactable.gd")
const Phone = preload("res://game/phone.gd")
const Tutorial = preload("res://game/tutorial.gd")
const Guide = preload("res://game/guide.gd")
const WARNING := 4.
const SPAWN_DISTANCE := 15.
const IDLE := {"axis":0., "up":false,"down":false,"use":false,"jump":false,"crouch":false,"run":false}

static func create() -> Dictionary:
	var s := {
		"version":1,"found":[],"note_left":0.,"rain":false,"p":Player.create(),"time":0., "phase":"out","line":"","light":1.,
		"blocks":Street.BLOCKS.duplicate(),"objects":Street.objects(),"cart":81.,
		"door":false,"gate":0.,"module":false,"noise":0.,"toss":{},
		"agents":[Brain.create(165.,135.,176.,-1), Brain.create(105.,84.,124.,1)],
		"events":[],"reason":"","radio":"intro","radio_left":6.,"stage":0,
		"reinforce":0.,"ring_in":0.,"timer":0.,"apparition":false,"alert":false,
		"prompt":"","goal":"","target":0.,"seen_water":false,"water_time":0.,
		"slot":0,"cleared":false,"entered":0.
	}
	objective(s)
	return s

static func say(s: Dictionary, id: String) -> void:
	s.radio = id
	s.radio_left = 10. if id == "final" else 6.

static func objective(s: Dictionary) -> void:
	match s.phase:
		"out":
			s.goal = "Module à Main Street   /   Vers la gauche"
			s.target = Street.MAIN
		"return":
			s.goal = "Sortie à droite   /   Puis %d s pour A" % int(Phone.LIMIT)
			s.target = 20.
		"A":
			s.goal = "A   /   Décrocher dans la cour de Washington"
			s.target = Street.COURT
		"B":
			s.goal = "A coupée   /   Décrocher sur B sous l’arche"
			s.target = Street.ARCH
	s.prompt = Interactable.hint(s)

static func reinforcements(s: Dictionary, dt: float) -> void:
	if s.reinforce <= 0.:
		return
	s.reinforce -= dt
	if s.reinforce > .000001:
		return
	s.reinforce = 0.
	var third: bool = s.agents.size() == 2
	var options := [49.,71.,24.] if third else [199.,224.,174.]
	for x in options:
		if absf(x-s.p.x) > SPAWN_DISTANCE:
			var a := Brain.create(x,48.,79.,1) if third else Brain.create(x,186.,236.,1)
			a.alert = 30.
			s.agents.append(a)
			break

# Ne pas enregistrer un contact imminent qui ferait boucler la reprise.
static func safe_to_save(s: Dictionary) -> bool:
	if s.p.hidden:
		return true
	for a in s.agents:
		if absf(a.x-s.p.x) < 4. and (a.state == "chase" or a.gauge >= 40.):
			return false
	return true

static func outbound(s: Dictionary) -> void:
	var x: float = s.p.x
	if s.stage == 0 and x < 179:
		say(s,"patrol")
		s.stage = 1
	elif s.stage == 1 and x <= 130 and safe_to_save(s):
		say(s,"crossing")
		s.stage = 2
		s.slot = 1
		s.events.append("checkpoint")
	elif s.stage == 2 and x < 93:
		say(s,"fork")
		s.stage = 3
	if x < 30. and not s.get("briefed",false) and not s.module:
		s.briefed = true
		say(s,"countdown")
	if s.module:
		s.phase = "return"
		s.slot = 2
		s.reinforce = WARNING
		for a in s.agents:
			a.alert = 30.
		say(s,"module")
		s.events.append("checkpoint")

static func inbound(s: Dictionary, dt: float) -> void:
	var x: float = s.p.x
	if s.phase == "return" and x >= 20.:
		Phone.switch(s,"A")
		s.entered = s.time
	if s.phase == "A" and s.radio == "module" and s.radio_left <= 1.85:
		say(s,"ring")
	if s.phase == "A" and not s.cleared and x >= 60:
		say(s,"clear")
		s.cleared = true
		s.events.append("boots")
	s.apparition = s.radio == "clear" and s.radio_left > 3.
	var before: String = s.phase
	Phone.tick(s,dt)
	if before == "A" and s.phase == "B":
		say(s,"cut")
		s.reinforce = WARNING

static func tick(s: Dictionary, c: Dictionary, dt: float) -> String:
	if s.get("lesson",{}):
		Tutorial.tick(s,c,dt)
		if not s.lesson:
			say(s,"handoff")
			objective(s)
		return "play"
	if s.phase == "won":
		return "won"
	s.time += dt
	s.note_left = maxf(0.,s.note_left-dt)
	s.radio_left = maxf(0.,s.radio_left-dt)
	s.noise = maxf(0.,s.noise-14.*dt)
	reinforcements(s,dt)
	# Le décrochage est arbitré sur la position affichée, avant capture ou coupure.
	if c.use:
		var action := Interactable.choice(s)
		if action in ["A","B"]:
			s.line = action
			Phone.switch(s,"won")
			say(s,"final")
			s.events.append("answer")
			return "won"
		Interactable.apply(s,action)
	Interactable.projectile(s,dt)
	Player.tick(s,c,dt)
	if s.p.x > 20 and s.p.x < 75 and s.p.y == 0:
		s.water_time += dt
		s.seen_water = s.water_time > 3.
	if s.phase == "out":
		outbound(s)
	else:
		inbound(s,dt)
	Street.illuminate(s,dt)
	var caught := Brain.tick(s,dt)
	var pursuit := false
	for a in s.agents:
		if a.state == "chase":
			pursuit = true
		if a.contact + .000001 >= Brain.T.CONTACT_TIME:
			s.reason = Guide.capture(a.last_stimulus)
	if pursuit and not s.alert:
		s.events.append("alert")
	s.alert = pursuit
	objective(s)
	if caught:
		s.events.append("caught")
		return "caught"
	return "play"
