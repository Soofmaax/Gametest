extends SceneTree
const D = preload("res://game/director.gd")
const Save = preload("res://game/checkpoint.gd")
const DT := 1./60.
var use := D.IDLE.duplicate()

func weather_and_legacy_save(path: String):
	var legacy := D.create()
	for field in ["rain","found","note_left"]: legacy.erase(field)
	assert(Save.new(path).freeze(legacy))
	var disk := Save.new(path)
	assert(disk.load_disk())
	var loaded := disk.restore()
	assert(loaded.rain and loaded.found.is_empty() and loaded.note_left==0.)
	assert(D.tick(loaded,D.IDLE,DT)=="play")
	for wet in [false,true]:
		var s := D.create()
		s.rain = wet
		s.found.append("track")
		assert(disk.freeze(s))
		s.found.append("box")
		assert(disk.load_disk())
		s = disk.restore()
		assert(s.rain == wet and s.found == ["track"])
		var a: Dictionary = s.agents[0]
		a.x = 102.
		a.dir = 1
		s.p.x = 105.
		assert(is_equal_approx(D.Brain.sight(s,a),125. if wet else 112.5))
		a.alert = 1.
		assert(is_equal_approx(D.Brain.sight(s,a),156.25))
		D.Brain.hear(s,109.3,0.,8.,1)
		assert(a.listen==0.)
		D.Brain.hear(s,108.8,0.,8.,1)
		assert((a.listen>0.) == (not wet))
		D.Brain.hear(s,108.3,0.,8.,1)
		assert(a.listen>0.)
	print("OK · ancienne sauvegarde, indices au checkpoint, portée du bruit et vision selon la météo")

func _initialize():
	use.use = true
	var path := "user://reprise-test-%s.tmp" % OS.get_process_id()
	weather_and_legacy_save(path)
	var save := Save.new(path)
	var s := D.create()
	assert(save.freeze(s))
	assert(save.restore() == s)
	s.p.x = 173.
	D.tick(s,use,DT)
	assert(s.p.can)
	D.tick(s,use,DT)
	assert(not s.p.can and not s.toss.is_empty())
	for i in 40: D.tick(s,D.IDLE,DT)
	assert(s.toss.is_empty() and s.events.has("can"))
	s.p.x = 129.
	D.tick(s,D.IDLE,DT)
	assert(s.slot == 1 and s.radio == "crossing")
	assert(save.freeze(s))
	s.p.x = 6.
	s.door = true
	s.cart = 77.
	D.tick(s,use,DT)
	assert(s.slot == 2 and s.module and s.phase == "return")
	assert(D.Street.near(s,"lamp",5.).warning)
	s.events.clear()
	assert(save.freeze(s))
	var disk := Save.new(path)
	assert(disk.load_disk())
	assert(disk.restore() == s)
	var expected := s.duplicate(true)
	for attempt in 20:
		s.p.x = 21.
		for i in 239: D.tick(s,D.IDLE,DT)
		assert(s.agents.size() == 2 and s.phase == "A" and s.gate == 0.)
		D.tick(s,D.IDLE,DT)
		assert(s.agents.size() == 3 and absf(s.agents[2].x-s.p.x)>15.)
		s.timer = DT
		D.tick(s,D.IDLE,DT)
		assert(s.phase == "B" and s.gate == 0. and s.radio == "cut")
		for i in 179: D.tick(s,D.IDLE,DT)
		assert(s.gate < 3.)
		D.tick(s,D.IDLE,DT)
		assert(s.gate == 3.)
		for i in 60: D.tick(s,D.IDLE,DT)
		assert(s.agents.size()==4 and s.timer == 0.)
		var guard: Dictionary = s.agents[2]
		guard.x = s.p.x-.2
		guard.y = 0.
		guard.dir = 1
		guard.gauge = 100.
		guard.state = "chase"
		guard.contact = 0.
		for i in 17:
			assert(D.tick(s,D.IDLE,DT) == "play")
		assert(D.tick(s,D.IDLE,DT) == "caught")
		s = disk.restore()
		assert(s == expected and s.agents.size()==2 and s.timer == 0.)
	assert(DirAccess.remove_absolute(ProjectSettings.globalize_path(path)) == OK)
	for line in ["A","B"]:
		s = save.restore()
		s.p.x = 97. if line == "A" else 240.
		s.gate = 0. if line == "A" else 3.
		D.Phone.switch(s,line)
		assert(D.tick(s,D.IDLE,DT) == "play")
		var guard: Dictionary = s.agents[0]
		guard.x = s.p.x
		guard.state = "chase"
		guard.contact = .29
		s.timer = DT if line == "A" else 0.
		assert(D.tick(s.duplicate(true),D.IDLE,DT) == "caught")
		assert(D.tick(s,use,DT) == "won" and s.line == line and s.radio == "final")
	print("OK · canette, alerte, disque, 20 captures, grille 3 s, renforts, égalités A/B")
	quit()
