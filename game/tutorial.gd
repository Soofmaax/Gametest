extends RefCounted

const Player = preload("res://game/player.gd")
const Interaction = preload("res://game/interactable.gd")
const Brain = preload("res://ai/brain.gd")
const Street = preload("res://game/water_street.gd")
const CAN := 173.
const COVER := 177.
const BEAM_LEFT := 197.65
const BEAM_RIGHT := 201.35
const CRATE := 204.
const STEPS := [
	["walk", 207.], ["box", CRATE], ["duck", 199.5], ["run", 187.],
	["box", 184.], ["hide", COVER], ["watch", 172.], ["can", CAN],
	["throw", 181.], ["hide", COVER]
]


static func start(s: Dictionary) -> void:
	if s.get("lesson",{}):
		return
	var initial := s.duplicate(true)
	s.lesson = {"initial":initial, "total":STEPS.size(), "step":0, "y":0.}
	s.p.x = 212.
	s.agents = []
	s.blocks.append(CRATE)
	for item in s.objects:
		if item.kind == "can" and item.x == CRATE:
			item.active = false
	s.radio = ""
	s.radio_left = 0.
	s.prompt = ""
	s.goal = "Adams Street"
	_next(s)
	Street.illuminate(s,0.)
	_hint(s)


static func skip(s: Dictionary) -> void:
	if not s.get("lesson",{}):
		return
	var initial: Dictionary = s.lesson.initial
	s.clear()
	s.merge(initial)
	s.lesson = {}


static func _next(s: Dictionary) -> void:
	var lesson: Dictionary = s.lesson
	var goal: Array = STEPS[lesson.step]
	lesson.kind = goal[0]
	lesson.focus = goal[1]
	lesson.step += 1
	lesson.elapsed = 0.
	s.target = lesson.focus
	if lesson.step == 6:
		s.agents.append(Brain.create(171.5,171.2,174.,1))


static func _finish(s: Dictionary) -> void:
	var guard: Dictionary = s.agents[0]
	var p: Dictionary = s.p
	skip(s)
	s.p = p
	s.light = 0.
	s.stage = 1
	s.events.append("checkpoint")
	# Reprise au calme. Le premier Agent termine l'enquête puis reprend
	# son circuit normal. La canette de l'exercice reste disponible en mission.
	var patrol: Dictionary = s.agents[0]
	guard.left = patrol.left
	guard.right = patrol.right
	guard.patrol_dir = -1
	s.agents[0] = guard
	# À Washington, la ronde a déjà couvert le temps d'un trajet direct
	# depuis le départ classique, indépendamment du temps d'apprentissage.
	var crossing: float = (Player.create().x - COVER) / Player.RUN
	Brain.move_agent(s,s.agents[1],crossing)


static func _say(s: Dictionary, text: String, action: String) -> void:
	s.lesson.text = text
	s.lesson.action = action


static func _hint(s: Dictionary) -> void:
	var p: Dictionary = s.p
	var focus: float = s.lesson.focus
	match s.lesson.step:
		1: _say(s,"Marche à gauche, vers Main Street.","left")
		2,5:
			if p.x > focus + 1.65:
				_say(s,"Approche de la caisse à gauche.","left")
			elif p.y > 0. or p.x < focus:
				_say(s,"Continue vers la gauche.","left")
			else:
				_say(s,"Saute en avançant vers la gauche.","left+jump")
		3: _say(s,"Reste accroupi sous la poutre.","left+crouch")
		4:
			if absf(p.x-192.) < 2.:
				_say(s,"Le métal s’entend de loin. Continue !","left+run")
			else:
				_say(s,"Cours à gauche, hors de la lumière.","left+run")
		6,10:
			if p.hidden:
				_say(s,"Le bruit l’attire. Observe sa torche.","")
			elif absf(p.x-COVER) <= 1.1:
				_say(s,"Cache-toi dans le renfoncement.","use")
			elif p.x > COVER:
				_say(s,"Va vers le renfoncement à gauche.","left")
			else:
				_say(s,"Reviens à la cachette à droite.","right")
		7:
			if s.lesson.elapsed < 2.5:
				_say(s,"À couvert, sa torche ne te voit pas.","")
			else:
				_say(s,"Sors. On va détourner son attention.","use")
		8:
			if Interaction.choice(s) == "can":
				_say(s,"Ramasse la canette.","use")
			else:
				_say(s,"Approche de la canette à gauche.","left")
		9:
			if p.dir < 0:
				_say(s,"Tourne-toi vers la droite.","right")
			else:
				_say(s,"Lance la canette à droite.","use")


static func _move(s: Dictionary, c: Dictionary, dt: float) -> void:
	var p: Dictionary = s.p
	var step: int = s.lesson.step
	var input := c.duplicate()
	input.jump = c.jump and step in [2,5]
	input.run = c.run and step >= 4
	if step == 3 and p.x < BEAM_RIGHT and not c.crouch:
		# On ne peut pas se relever sous la poutre.
		input.crouch = true
		input.axis = 0.
	if step == 4 and c.axis <= 0. and not (c.run and c.axis < 0 and not c.crouch):
		input.axis = 0.
		p.vx = 0.
	var old_x: float = p.x
	Player.tick(s,input,dt)
	# Le portique reste solide même si l'on saute depuis la caisse.
	if step <= 3 and (step < 3 or not p.crouch):
		p.x = maxf(p.x,BEAM_RIGHT)
	elif step >= 4:
		p.x = minf(p.x,BEAM_LEFT)
	if step >= 6:
		p.x = clampf(p.x,172.,183.)
	if step == 9:
		p.x = clampf(p.x,172.,174.2)
	if p.x == old_x:
		p.vx = 0.


static func _advance(s: Dictionary, c: Dictionary) -> void:
	var p: Dictionary = s.p
	var x: float = p.x
	match s.lesson.step:
		1:
			if x <= 207. and not p.crouch:
				_next(s)
		2:
			if x < 203. and p.ground and p.y == 0.:
				_next(s)
		3:
			if x <= BEAM_LEFT and p.crouch:
				_next(s)
		4:
			if x <= 187. and p.vx < 0.:
				_next(s)
		5:
			if x < 183. and p.ground and p.y == 0.:
				_next(s)
		6,10:
			if c.use and Interaction.choice(s) == "hide":
				Interaction.apply(s,"hide")
				if s.lesson.step == 6:
					_next(s)
		7:
			if c.use and s.lesson.elapsed >= 2.5:
				Interaction.apply(s,"exit")
				_next(s)
		8:
			if c.use and Interaction.choice(s) == "can":
				Interaction.apply(s,"can")
				_next(s)
		9:
			if c.use and p.dir > 0 and Interaction.choice(s) == "throw":
				Interaction.apply(s,"throw")
				_next(s)


static func _demo(s: Dictionary, dt: float) -> void:
	var guard: Dictionary = s.agents[0]
	if guard.priority == 3:
		# Le véritable impact de la canette a déclenché l'ouïe. Garder la
		# fenêtre d'enquête ouverte tant que le joueur apprend à revenir.
		guard.state = "investigate"
		Brain.move_agent(s,guard,dt)
		if s.p.hidden:
			s.lesson.watch = s.lesson.get("watch",0.) + dt
			if s.lesson.watch >= 1. and guard.x == guard.sound_x:
				_finish(s)
	else:
		# La ronde est visible, sans acquisition de cible dans la démo.
		Brain.move_agent(s,guard,dt)


static func tick(s: Dictionary, c: Dictionary, dt: float) -> void:
	s.time += dt
	s.lesson.elapsed += dt
	s.noise = maxf(0.,s.noise-14.*dt)
	_move(s,c,dt)
	var light: float = s.light
	Street.illuminate(s,dt)
	if s.lesson.step == 4 and light != s.light:
		s.events.append("buzz" if s.light == 1. else "click")
	_advance(s,c)
	Interaction.projectile(s,dt)
	if s.lesson.step >= 6:
		_demo(s,dt)
	if s.lesson:
		_hint(s)
