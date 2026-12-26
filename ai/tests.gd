extends SceneTree

const Brain = preload("res://ai/brain.gd")
const Nav = preload("res://ai/navigation.gd")
const DT := 1.0 / 60.0
var failures := 0
var checks := 0


func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL ", label)


func level() -> Dictionary:
	return {
		"p": {"x": 105.0, "y": 0.0, "hidden": false, "crouch": false},
		"agents": [Brain.create(102, 90, 110, 1)],
		"blocks": [12.,45.,67.,87.,118.,150.,184.,227.],
		"light": 1.0, "time": 0.0, "cart": 81., "door": false, "gate": 0.,
	}


func vision() -> void:
	var s := level()
	var a = s.agents[0]
	check(Brain.sight(s, a) == 125.0, "proche")
	s.p.x = 112.0
	check(Brain.sight(s, a) == 60.0, "limite de portée")
	s.p.x += 0.1
	check(Brain.sight(s, a) == 0.0, "hors de portée")
	s.p.x = 101.9
	check(Brain.sight(s, a) == 0.0, "derrière")
	s.p.x = 105.
	s.p.y = 2.2
	check(Brain.sight(s, a) == 0., "hors cône")
	s.p.y = 2.
	check(Brain.sight(s, a) > 0., "bord du cône")
	s.p.y = 0.
	s.light = 0.5
	s.p.crouch = true
	check(Brain.sight(s, a) == 37.5, "accroupi dans la pénombre")
	s.light = 0.
	s.p.x = 104.
	check(Brain.sight(s, a) == 0., "ombre")
	s.p.x = 103.99
	check(Brain.sight(s, a) > 0., "ombre proche")
	s.light = 1.
	s.p.hidden = true
	check(Brain.sight(s, a) == 0., "renfoncement")
	s.p.hidden = false
	a.x = 115.
	s.p.x = 119.
	check(Brain.sight(s, a) == 0., "caisse")
	s.p.crouch = false
	check(Brain.sight(s, a) > 0., "dépasse de la caisse")
	a.x = 32.
	s.p.x = 34.
	check(Brain.sight(s, a) == 0., "porte fermée")
	s.door = true
	check(Brain.sight(s, a) > 0., "porte ouverte")
	s.p.x = 40.
	s.p.y = 4.
	check(Brain.sight(s, a) == 0., "toit opaque")
	a.x = 212.
	s.p.x = 216.
	s.p.y = 0.
	check(Brain.sight(s, a) == 0., "grille")
	s.gate = 3.
	check(Brain.sight(s, a) > 0., "grille levée")


func hearing() -> void:
	var s := level()
	var a = s.agents[0]
	a.x = 31.
	Brain.hear(s, 35.1, 0., 10., 4)
	Brain.hear(s, 22.9, 0., 10., 4)
	check(a.priority == -1, "mur et pluie")
	Brain.hear(s, 35., 0., 10., 4)
	Brain.hear(s, 30., 0., 10., 3)
	check(a.sound_x == 35., "priorité")
	Brain.hear(s, 23., 0., 10., 4)
	check(a.sound_x == 23., "plus récent")
	a.gauge = 80.
	Brain.tick(s, DT)
	check(a.state == "investigate" and a.x < 31, "enquête avant suspicion")
	a.state = "disabled"
	var old: float = a.x
	Brain.hear(s, 31., 0., 10., 6)
	check(not Brain.tick(s, DT) and a.x == old and a.priority == 4, "désactivé")


func states() -> void:
	var s := level()
	var a = s.agents[0]
	for i in 20:
		Brain.tick(s, DT)
	check(a.state == "suspicion", "suspicion")
	for i in 29:
		Brain.tick(s, DT)
	check(a.state == "chase", "poursuite")
	Brain.hear(s, a.x, 0., 20., 99)
	check(a.priority == -1, "priorité chasse")
	s.p.hidden = true
	s.p.x += 2.
	for i in 59:
		check(not Brain.tick(s, DT), "aucune capture caché")
	check(a.state == "chase" and a.last_x == 105., "dernière position vue")
	Brain.tick(s, DT)
	check(a.state == "search" and is_equal_approx(a.gauge, 70.), "perte de vue")
	Brain.hear(s, a.x, 0., 20., 99)
	check(a.priority == -1, "priorité recherche")
	for target in [105., 109., 101.]:
		for i in 239:
			Brain.tick(s, DT)
		check(is_equal_approx(a.x, target), "point de recherche " + str(target))
		Brain.tick(s, DT)
	check(a.state == "patrol" and a.alert == 30., "fin recherche")
	for i in 1801:
		Brain.tick(s, DT)
	check(a.alert == 0., "fin vigilance")

	a.x = 104.8
	a.dir = 1
	a.gauge = 100.
	s.p.x = 105.
	s.p.hidden = false
	for i in 17:
		check(not Brain.tick(s, DT), "délai capture")
	check(Brain.tick(s, DT), "capture à 300 ms")
	s.p.hidden = true
	check(not Brain.tick(s, DT) and a.contact == 0., "interruption contact")


func crossing() -> void:
	var s := level()
	s.p.x = 112.
	var caught := false
	for i in 180:
		s.p.x -= 5.0 * DT
		if Brain.tick(s, DT):
			caught = true
			break
	check(caught, "sprinter face à une torche conduit à une capture")
	s = level()
	s.p.x = 109.
	s.p.crouch = true
	s.light = 0.
	for i in 300:
		s.p.x -= 1.5 * DT
		if i % 36 == 0:
			Brain.hear(s, s.p.x, 0., 1., 0)
		if Brain.tick(s, DT):
			check(false, "traversée en silence dans le noir")
			return
	check(s.p.x < s.agents[0].x, "l’agent est dépassé")


func navigation() -> void:
	var s := level()
	s.p.hidden = true
	var a = s.agents[0]
	a.x = 210.
	a.right = 225.
	for i in 600:
		Brain.tick(s, DT)
		check(a.x < 214., "grille infranchissable")
	check(a.x < 210., "redémarrage sans téléportation")
	a = Brain.create(21., 10., 90., 1)
	s.agents = [a]
	for i in 3100:
		Brain.tick(s, DT)
	check(a.x > 75. and not a.high, "contournement par le toit")
	s.door = true
	for i in 3000:
		Brain.tick(s, DT)
	check(a.x < 32. and not a.high, "retour porte ouverte")


func endurance() -> void:
	var s := level()
	s.p.hidden = true
	s.agents = [
		Brain.create(165.,135.,176.,1), Brain.create(105.,84.,124.,-1),
		Brain.create(18.,5.,90.,1), Brain.create(192.,170.,235.,1),
	]
	var links := {}
	# Mesure indépendante du détecteur interne de blocage.
	for a in s.agents:
		a.previous = Vector2(a.x, a.y)
		a.stationary_frames = 0
	for frame in 1800 * 60:
		if frame == 600 * 60:
			s.door = true
		if frame == 900 * 60:
			s.gate = 3.
		Brain.tick(s, DT)
		for a in s.agents:
			links[a.link] = true
			var here := Vector2(a.x, a.y)
			a.stationary_frames = a.stationary_frames + 1 if a.previous == here else 0
			a.previous = here
			if a.stationary_frames > 180 or (a.x > 214. and s.gate < 3.) or (
					not s.door and absf(a.x - 33.) < 0.35 and a.y < 4.):
				check(false, "blocage ou traversée " + str(a))
				return
			if absf(a.x - s.cart) < 0.5 and a.y < 1.1:
				check(false, "traversée chariot " + str(a))
				return
			for b in s.blocks:
				if absf(a.x - b) < 0.5 and a.y < 1.1:
					check(false, "traversée caisse " + str(a))
					return
	for link in ["walk", "jump", "ladder", "door", "stairs"]:
		check(links.has(link), "liaison " + link)
	print("30 min simulées à 60 Hz, quatre rondes ", links)


func _initialize() -> void:
	vision()
	hearing()
	states()
	crossing()
	navigation()
	endurance()
	print("IA : %d vérifications, %d échecs" % [checks, failures])
	quit(1 if failures else 0)
