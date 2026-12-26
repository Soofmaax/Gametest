extends RefCounted

## Conseils de terrain. Le guide lit la scène sans agir sur la simulation.
## Sa mémoire est propre à une tentative, sans donnée requise dans les anciennes parties.
const Street = preload("res://game/water_street.gd")
const Phone = preload("res://game/phone.gd")
const Action = preload("res://game/interactable.gd")
const Player = preload("res://game/player.gd")
const FIRST := 11.
const SECOND := 26.
const REPEAT := 24.
const DURATION := 6.

var phase := ""
var best := INF
var stalled := 0.
var next_hint := FIRST
var remaining := 0.
var requested := false

static func danger(s: Dictionary) -> String:
	var warning := ""
	for agent in s.agents:
		if absf(agent.x-s.p.x) > 15.:
			continue
		match agent.state:
			"chase": return "Poursuite · Brise le contact visuel"
			"suspicion": warning = "Soupçon · Passe à couvert"
			"investigate":
				if not warning: warning = "Bruit entendu · Il vérifie"
			"search":
				if not warning: warning = "Recherche · Reste à couvert"
	return warning

static func capture(cause: String) -> String:
	match cause:
		"Bruit suivi d’un contact visuel": return "Un bruit l’a attiré. Il t’a vu puis rattrapé."
		"Repéré en pleine lumière": return "Il t’a vu en pleine lumière puis rattrapé."
		"Repéré dans la pénombre": return "Il t’a vu dans la pénombre puis rattrapé."
		"Trop près dans l’ombre": return "Même dans l’ombre, tu étais trop près de lui."
	return "L’Agent en poursuite est resté au contact."

static func advice(s: Dictionary, precise: bool) -> String:
	var x: float = s.p.x
	var choice := Action.choice(s)
	if choice in ["A","B"]:
		return "Le téléphone sonne ici. [use] pour décrocher sur " + choice + "."
	if choice == "module":
		return "[use] pour prendre le module. À la sortie, tu auras 65 s pour A."
	if s.p.hidden:
		return "Attends que la torche s’éloigne. [use] pour sortir." if precise else "Observe la patrouille depuis ta cachette."
	if s.phase == "B":
		if x > Street.ARCH+1.55: return "Tu as dépassé B. Reviens à gauche sous l’arche."
		if x > 210. and s.gate < Phone.OPEN_TIME: return "La grille s’ouvre. Attends près des marches."
		if x > 214.: return "Passe les marches. [use] près du combiné qui sonne sous l’arche."
		return "A est coupée. Rejoins la grille à droite, puis le téléphone B sous l’arche."
	if s.phase == "A" and x > Street.COURT+1.55:
		return "La cour de Washington est derrière toi. Reviens à gauche pour A."
	if s.phase == "return":
		return "Sors à droite. Le compte à rebours de 65 s commence à la sortie."
	if precise and s.p.ground:
		if choice == "door": return "[use] pour forcer la porte. Attention au bruit."
		if choice == "cart": return "[use] pour pousser le chariot, ou saute pour passer par le quai."
		if Player.ladder(s) >= 0.:
			return "[down] pour descendre de l’échelle." if s.p.y >= 4. else "[up] pour monter à l’échelle."
		if s.p.y == 0.:
			for obstacle in s.blocks + [s.cart]:
				if absf(x-obstacle) < 3.:
					return "Garde la direction et appuie sur [jump] au pied de la caisse." if obstacle != s.cart else "Garde la direction et appuie sur [jump] près du chariot."
	if s.phase == "A":
		return "À droite, vers Washington. [use] au téléphone qui sonne avant la coupure."
	if x < Street.MAIN-1.55: return "Le module est juste à droite dans l’entrepôt."
	if x < 20.: return "Dans l’entrepôt, cherche le module à gauche, après la caisse."
	if x <= 75.:
		if s.p.y >= 4.: return "Suis le toit vers la gauche. Descends au bout, près de Main."
		if not s.door and x > Street.Nav.DOOR: return "Sous le quai, avance à gauche vers la porte de l’entrepôt."
		return "Continue à gauche sous le quai jusqu’à Main Street."
	if x < 94.:
		return "Pousse le chariot depuis sa droite pour atteindre l’échelle." if precise else "À gauche, choisis le toit par l’échelle ou le passage sous le quai."
	if precise and x < 180.:
		if s.p.can: return "Tourne-toi puis lance la canette avec [use] pour détourner la patrouille."
		return "Avance accroupi avec [crouch] et utilise les renfoncements."
	return "Pars à gauche. Traverse Washington pour récupérer le module à Main."

func remind(s: Dictionary):
	s.tip = advice(s,true)
	remaining = DURATION
	requested = true

func update(s: Dictionary, dt: float, enabled: bool):
	s.danger = danger(s)
	var distance := absf(s.target-s.p.x)
	if phase != s.phase or distance <= best-2.:
		phase = s.phase
		best = distance
		stalled = 0.
		next_hint = FIRST
		if not requested:
			remaining = 0.
	stalled += dt
	remaining = maxf(0.,remaining-dt)
	if remaining <= 0. or (not enabled and not requested):
		s.tip = ""
		requested = false
	if not enabled or remaining > 0. or s.radio_left > 0. or s.danger or stalled < next_hint:
		return
	s.tip = advice(s,next_hint != FIRST)
	remaining = DURATION
	next_hint = SECOND if next_hint == FIRST else stalled + REPEAT
