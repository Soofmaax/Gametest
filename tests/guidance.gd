extends SceneTree

const Director = preload("res://game/director.gd")
const Guide = Director.Guide
const Learner = preload("res://tests/learner.gd")
const DT := 1./60.

class Exercise extends "res://game/mission.gd":
	var learner := Learner.new()
	func read_controls() -> Dictionary:
		if s.get("lesson",{}):
			return learner.drive(s)
		return Director.IDLE

func _initialize():
	verify.call_deferred()

func advice():
	var s := Director.create()
	var guide := Guide.new()
	s.radio_left = 0.
	s.p.x = 82.
	guide.update(s,10.,true)
	assert(not s.tip)
	guide.update(s,1.1,true)
	assert("toit" in s.tip)
	guide.update(s,7.,true)
	assert(not s.tip)
	guide.update(s,8.,true)
	assert("chariot" in s.tip and "[use]" in s.tip)
	guide.update(s,10.,true)
	assert(not s.tip)
	guide.update(s,14.,true)
	assert("chariot" in s.tip)
	s.p.x -= 3.
	guide.update(s,DT,true)
	assert(not s.tip)
	guide.update(s,70.,false)
	assert(not s.tip)
	s.p.x = Director.Street.MAIN
	guide.remind(s)
	guide.update(s,DT,false)
	assert("[use]" in s.tip and "65 s" in s.tip)
	guide.update(s,7.,false)
	assert(not s.tip)
	var guard: Dictionary = s.agents[0]
	guard.x = s.p.x+4.
	for state in ["suspicion","investigate","chase"]:
		guard.state = state
		guide.update(s,15.,true)
		assert(not s.tip and s.danger)
		assert(("Poursuite" in s.danger) == (state == "chase"))
	assert("bruit" in Guide.capture("Bruit suivi d’un contact visuel"))
	assert("lumière" in Guide.capture("Repéré en pleine lumière"))
	assert("contact" in Guide.capture(""))
	print("OK · indices gradués, répétition, priorité au danger, rappel et désactivation")

func countdown():
	var s := Director.create()
	s.p.x = 29.
	Director.tick(s,Director.IDLE,DT)
	assert(s.radio == "countdown" and s.timer == 0.)
	s.p.x = Director.Street.MAIN
	var act := Director.IDLE.duplicate()
	act.use = true
	Director.tick(s,act,DT)
	assert(s.phase == "return" and s.timer == 0. and "65 s" in s.goal)
	s.p.x = 20.
	Director.tick(s,Director.IDLE,DT)
	assert(s.phase == "A" and is_equal_approx(s.timer,65.-DT))
	s.p.x = Director.Street.COURT
	assert("[use]" in Guide.advice(s,false))
	for i in 65*60-2:
		Director.inbound(s,DT)
	assert(s.phase == "A")
	Director.inbound(s,DT)
	Director.objective(s)
	assert(s.phase == "B" and s.radio == "cut" and "arche" in Guide.advice(s,false))
	s.p.x = Director.Street.ARCH
	assert("[use]" in Guide.advice(s,true))
	print("OK · annonce avant la prise, départ à la sortie, coupure A, rappel B et décrochage")

func verify():
	advice()
	countdown()
	var m := Exercise.new()
	var path := "user://exercice-%d.tmp" % OS.get_process_id()
	m.save.path = path
	m.ui.b.profile = path + ".cfg"
	root.add_child(m)
	m.set_physics_process(false)
	m.command("new")
	var previous := 0
	for frame in 60*60:
		if not m.s.get("lesson",{}):
			break
		var step: int = m.s.lesson.step
		if step != previous:
			assert(step == previous+1)
			previous = step
			m.render(DT)
			assert(m.ui.audio.last_line == "learn%d" % step)
			assert(m.save.load_disk() and m.save.snapshot.lesson.step == step)
			m.command("title")
			m.command("resume")
			assert(m.s.lesson.step == step and m.s == m.save.snapshot)
		m._physics_process(DT)
	assert(previous == 10 and not m.s.lesson and m.s.p.hidden)
	assert(m.save.load_disk() and m.save.snapshot.p.hidden and not m.save.snapshot.lesson)
	m.command("restart")
	assert(m.s.p.x == 177. and m.s.slot == 0)
	print("OK · dix sauvegardes et voix, reprise à couvert devant la première patrouille")
	# Le chrono et les menaces restent exactement où le joueur les a laissés.
	Director.Phone.switch(m.s,"A")
	m.s.timer = 1.25
	m.s.agents[0].state = "chase"
	m.command("pause")
	var frozen := m.s.duplicate(true)
	var checkpoint := m.save.restore()
	for abandon in [true,false]:
		m.command("replay_tutorial")
		assert(m.s.practice and m.mode == "play")
		for frame in (500 if abandon else 60*60):
			m._physics_process(DT)
			if m.mode == "pause":
				break
		if abandon:
			m.command("pause")
			m.command("leave_practice")
		assert(m.mode == "pause" and m.s == frozen)
		assert(m.save.load_disk() and m.save.restore() == checkpoint)
	m.command("remind")
	assert(m.mode == "play" and m.s.tip)
	m.command("new")
	m.command("pause")
	m.command("skip_tutorial")
	assert(m.mode == "play" and not m.s.lesson and m.s.p.x == 201.)
	assert(m.save.load_disk() and not m.save.snapshot.lesson)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("OK · répétition libre ou interrompue sans altérer la partie, rappel et passage")
	m.shutdown()
