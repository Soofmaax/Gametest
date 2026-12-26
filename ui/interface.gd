extends CanvasLayer

signal command(action: String)

const Dossier = preload("res://ui/dossier.gd")
const BIND := preload("res://ui/bindings.gd")
const LINES := preload("res://ui/lines.gd").TEXT
const TITLE := preload("res://ui/Anton.ttf")
const BODY := preload("res://ui/DejaVuSans.ttf")
const INK := Color("091419")
const LIGHT := Color("f1eee4")
const DIM := Color("aac2c4")
const AMBER := Color("ffc06e")
const CORAL := Color("ff7766")
const PANEL := Color(0.018, 0.045, 0.06, 0.88)
const BAR := Color(1, 1, 1, 0.14)
const OPTIONS := ["assist", "subtitles", "reduced", "sound", "stereo", "downpour"]
const TOGGLES := ["Repères de bruit et de direction", "Sous-titres", "Réduire secousses et flashs", "Audio", "Spatialisation stéréo", "Pluie fictive  ·  nouvelle partie"]
var b := BIND.new()
var audio := preload("res://ui/operator.gd").new()
var reduced: bool:
	get: return b.reduced
var canvas := Control.new()
var mode := ""
var s: Dictionary
var street: Node3D
var has_save := false
var page := ""
var index := 0
var column := 0
var listen := false
var targets: Array[Rect2] = []
var stick := -1
var blocked_until := 0
var gradient := GradientTexture2D.new()

func _ready():
	b.load_settings()
	layer = 8
	add_child(audio)
	add_child(canvas)
	canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.draw.connect(_paint)
	gradient.gradient = Gradient.new()
	gradient.gradient.colors = [Color("030b10fa"), Color("030b10bc"), Color("030b1000")]
	gradient.gradient.offsets = [0.0, 0.32, 0.82]
	gradient.width = 512

func controls() -> Dictionary:
	var actions := b.controls()
	if Engine.get_physics_frames() <= blocked_until:
		actions.jump = false
		actions.use = false
	return actions

func sync(new_mode: String, state: Dictionary, world: Node3D, save: bool):
	s = state
	street = world
	has_save = save
	if new_mode != mode:
		mode = new_mode
		_open("")
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN if mode in ["play", "caught"] else Input.MOUSE_MODE_VISIBLE
	audio.pan_strength = float(b.stereo)
	audio.sync(mode, s, b.sound)
	canvas.queue_redraw()

func _open(tab: String, row := 0):
	if page == "archive": audio.listen("")
	page = tab
	index = row
	listen = false
	targets.clear()

func _entries() -> Array:
	match page:
		"archive": return Dossier.entries(s)
		"sky","help": return ["Retour"]
		"config": return ["Commandes"] + TOGGLES + ["Retour"]
		"bind": return BIND.LABELS + ["Rétablir AZERTY", "Rétablir QWERTY", "Retour"]
		"confirm": return ["Annuler", "Remplacer la sauvegarde"]
	match mode:
		"title":
			var entries := ["Nouvelle mission", "Guide de terrain", "Options", Dossier.SKY, "Quitter"]
			if has_save:
				entries.push_front("Reprendre")
			return entries
		"pause": return ["Continuer", "Dernier point de reprise", "Guide de terrain", "Options", "Menu principal"]
		"won": return [Dossier.HEADING, "Menu principal", "Nouvelle mission", "Quitter"]
	return []

func _send(cmd: String):
	blocked_until = Engine.get_physics_frames() + 1
	command.emit(cmd)

func _back():
	match page:
		"archive": _open("")
		"sky": _open("", _entries_root().find(Dossier.SKY))
		"bind": _open("config")
		"help": _open("", _entries_root().find("Guide de terrain"))
		"config": _open("", _entries_root().find("Options"))
		"confirm": _open("")
		_:
			if mode == "pause":
				_send("continue")

func _entries_root() -> Array:
	page = ""
	return _entries()

func _select():
	audio.cue("click")
	if page == "archive" and index != 6:
		if index >= 2:
			var id: String = Dossier.Archive.NOTES.keys()[index-2]
			if id in s.get("found",[]): audio.listen(Dossier.Archive.NOTES[id].sound)
		return
	if page == "bind" and index < BIND.ACTIONS.size():
		listen = true
		return
	if page == "config" and index > 0 and index <= OPTIONS.size():
		var key: String = OPTIONS[index-1]
		b.set(key, not b.get(key))
		b.save()
		return
	match _entries()[index]:
		"Retour", "Annuler": _back()
		"Reprendre": _send("resume")
		"Nouvelle mission":
			if has_save and mode == "title":
				_open("confirm")
			else:
				_send("new")
		"Remplacer la sauvegarde": _send("new")
		Dossier.HEADING: _open("archive")
		Dossier.SKY: _open("sky")
		"Guide de terrain": _open("help")
		"Options": _open("config")
		"Commandes":
			column = int(b.joy)
			_open("bind")
		"Rétablir AZERTY": b.defaults(true)
		"Rétablir QWERTY": b.defaults(false)
		"Continuer": _send("continue")
		"Dernier point de reprise": _send("restart")
		"Menu principal": _send("title")
		"Quitter": _send("quit")

func _input(e: InputEvent):
	var code := b.code_of(e)
	if code:
		b.joy = code < 0
	if e is InputEventJoypadMotion and absf(e.axis_value) < 0.45 and stick == e.axis:
		stick = -1
	if mode == "play":
		if code and e.is_action_pressed("runner_pause"):
			if e is InputEventJoypadMotion and stick == e.axis:
				return
			if e is InputEventJoypadMotion:
				stick = e.axis
			_send("pause")
		return
	if mode not in ["title", "pause", "won"]:
		return
	if e is InputEventJoypadMotion:
		if stick == e.axis:
			return
		if code:
			stick = e.axis
	if listen:
		if (code == KEY_ESCAPE and column == 1) or (code == -2 and column == 0) or (e is InputEventMouseButton and e.pressed):
			listen = false
		elif code and code != KEY_F3 and (code < 0) == (column == 1):
			b.assign(index, code)
			listen = false
		return
	if e is InputEventMouseMotion or e is InputEventMouseButton:
		for i in targets.size():
			if targets[i].has_point(e.position):
				index = i
				column = int(e.position.x > 615)
				if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
					_select()
				break
		return
	if not code:
		return
	if code == KEY_ESCAPE or code == -2 or (mode == "pause" and code == -7):
		_back()
	elif code in [KEY_ENTER, KEY_SPACE, KEY_KP_ENTER, -1]:
		_select()
	elif code in [KEY_LEFT, -14, -100, KEY_RIGHT, -15, -101, KEY_TAB]:
		column = 1 - column
	elif code in [KEY_UP, KEY_DOWN, -12, -13, -102, -103]:
		var dir := -1 if code in [KEY_UP, -12, -102] else 1
		index = wrapi(index + dir, 0, _entries().size())
		audio.cue("click")

# Les coordonnées de texte désignent la ligne de base.
func _text(x: float, y: float, text: String, size: int, color := LIGHT, width := -1.0, font: Font = null):
	canvas.draw_string(font if font else BODY, Vector2(x, y), text,
		HORIZONTAL_ALIGNMENT_CENTER if width > 0 else HORIZONTAL_ALIGNMENT_LEFT, width, size, color)

func _box(x, y, w, h, color: Color):
	canvas.draw_rect(Rect2(x, y, w, h), color)

func _badge(text: String):
	for i in 9:
		var h = [4,10,19,9,24,16,6,13,4][i]
		_box(86+i*4, 97-h/2.0, 2, h, AMBER)
	_text(135, 103, text, 16, AMBER)

func _paint():
	match mode:
		"play": _hud()
		"caught":
			_box(0, 0, 1280, 720, Color("060e13cd"))
			_text(0, 344, "INTERCEPTÉ", 60, CORAL, 1280, TITLE)
			_text(0, 393, s.get("reason", "L’Agent est trop près."), 21, LIGHT, 1280)
		"title", "pause", "won": _menu()
	if mode in ["play","won"] and b.subtitles and audio.civil_id:
		_caption(LINES[audio.civil_id],preload("res://ui/lines.gd").SPEAKER[audio.civil_id])
	elif page == "" and mode in ["play", "won"] and b.subtitles and s.radio_left > 0 and s.radio in LINES:
		_caption(LINES[s.radio])

func _menu():
	var title := mode == "title" and page == ""
	canvas.draw_texture_rect(gradient, Rect2(0,0,1280,720), false)
	if not title:
		_box(0,0,1280,720,Color("030b10ae"))
	targets.clear()
	var y := 292
	var height := 55
	var w := 415
	match page:
		"archive":
			Dossier.page(self)
			y = 210
			w = 379
			height = 51
		"sky":
			_badge("BROOKLYN    /    2003")
			_text(82,196,"LE CIEL DE DUMBO",46,LIGHT,-1,TITLE)
			_text(85,263,"Soirée d’été, bien après la panne.",18,DIM)
			_text(85,308,"Heure choisie pour la fiction.",18,DIM)
			_text(85,338,"Ciel calculé depuis Water Street.",18,DIM)
			Dossier.sky(self,Vector2(485,130))
			y = 452
			w = 336
		"bind":
			_text(85, 84, "COMMANDES", 46, LIGHT, -1, TITLE)
			_text(433, 83, "CLAVIER", 15, AMBER)
			_text(633, 83, "MANETTE", 15, AMBER)
			y = 110
			height = 42
			w = 741
			_text(85, 669, "Choisissez une case et validez pour la modifier. Une touche déjà affectée sera échangée.", 17, DIM)
			if listen:
				_text(885, 190, "EN ÉCOUTE", 32, AMBER, -1, TITLE)
				_text(885, 235, "Pressez une touche." if column == 0 else "Actionnez la manette.", 20)
				_text(885, 278, "Cliquez pour annuler.", 18, DIM)
		"help":
			_badge("MISSION   /   01")
			_text(84, 192, "GUIDE DE TERRAIN", 60, LIGHT, -1, TITLE)
			var tips := [
				"[left] et [right]   Déplacement      [run]   Course      [jump]   Saut      [up] et [down]   Échelle",
				"[crouch]   Furtivité      [use]   Interaction      [pause]   Pause",
				"Traversez les ombres accroupi. Une torche ou du verre brisé peut vous trahir.",
				"Si la jauge devient rouge, coupez la ligne de vue, puis changez de cachette.",
				"Récupérez le module à gauche. Au retour, décrochez le combiné qui sonne.",
				"En cas de coupure, rejoignez l’arche. Les repères se règlent dans Options."
			]
			for i in tips.size():
				_text(86, 265+i*46, b.hint(tips[i]), 21, AMBER if i < 2 else LIGHT)
			y = 561
		"confirm":
			_badge("NOUVELLE MISSION")
			_text(84, 196, "RECOMMENCER ?", 60, LIGHT, -1, TITLE)
			_text(86, 247, "Le point de reprise actuel sera effacé.", 21)
		"config":
			_badge("RÉGLAGES")
			_text(84, 196, "OPTIONS", 60, LIGHT, -1, TITLE)
			y = 228
			height = 49
			w = 507
		_:
			if title:
				_badge("MISSION   /   01")
				_text(80, 259, "BLACKOUT", 148, LIGHT, -1, TITLE)
				_text(87, 309, "D U M B O      /      B R O O K L Y N      •      2 0 0 3", 15, DIM)
				y = 341
				height = 48
				w = 343
			elif mode == "won":
				w = 455
				_badge("LIGNE   /   "+s.line)
				_text(84, 209, "EXTRACTION RÉUSSIE", 71, LIGHT, -1, TITLE)
				_text(86, 252, "Temps de mission    "+_clock(s.time), 20, DIM)
			else:
				_badge("MISSION   /   01")
				_text(84, 196, "PAUSE", 60, LIGHT, -1, TITLE)
				_text(86, 247, s.goal, 21)
			if mode != "won":
				_text(86, 664, "Stick   /   Sélection       A   /   Valider" if b.joy else "↑  ↓   Sélection       Entrée   Valider", 15, DIM)
	var items := _entries()
	for i in items.size():
		var selected := i == index
		var text_color := AMBER if selected else LIGHT
		var row := y + height*i
		var baseline := row+height/2.0+7.0
		targets.append(Rect2(82,row,w,height))
		_box(82,row,w,1,BAR)
		if selected:
			_box(82,row,w,height,Color("ffb05421"))
			_box(82,row,4,height,AMBER)
		_text(103,baseline,items[i],20,text_color)
		if page == "bind" and i < BIND.ACTIONS.size():
			for j in 2:
				var active := selected and j == column
				var name := b.label(b.pad[i] if j else b.keys[i])
				if active:
					_box(417+j*200,row+3,198,height-6,AMBER)
				_text(433+j*200,baseline,"…" if active and listen else name,18,INK if active else DIM)
		elif page == "config" and i > 0 and i <= OPTIONS.size():
			_text(490,baseline,"OUI" if b.get(OPTIONS[i-1]) else "NON",16,text_color)
		elif selected:
			_text(82+w-35,baseline,"›",26,AMBER)
	_box(82,y+height*items.size(),w,1,BAR)

func _clock(t: float) -> String:
	return "%02d:%02d" % [floori(t/60.0), int(t)%60]

func _caption(text: String, speaker := "OPÉRATEUR"):
	var lines := [""]
	for word in text.split(" "):
		if lines.back().length() + word.length() > 71:
			lines.append("")
		lines[-1] += (" " if lines[-1] else "") + word
	var w := 0.0
	for part in lines:
		w = maxf(w, BODY.get_string_size(part,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x)
	var y := 674 - (lines.size()-1)*27
	_box(620-w/2, y-56, w+40, 74+(lines.size()-1)*27, PANEL)
	_text(0, y-31, speaker, 14, AMBER, 1280)
	for i in lines.size():
		_text(0, y+i*27, lines[i], 20, LIGHT, 1280)

func _pill(x: float, y: float, text: String, color: Color, fs := 18):
	var w := BODY.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x
	x = clampf(x, w/2.0+25, 1255-w/2.0)
	_box(x-w/2.0-14,y-fs-8,w+28,fs+21,PANEL)
	_text(x-w/2.0,y,text,fs,color)

func _hud():
	var goal: String = s.goal
	if b.assist:
		var dist: float = s.target-s.p.x
		goal += "     %s  %d m" % ["←" if dist < 0 else "→", ceili(absf(dist))]
	var width := BODY.get_string_size(goal,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x
	_box(34,31,width+39,45,PANEL)
	_box(34,31,3,45,AMBER)
	_text(53,60,goal,18)
	if s.phase == "A":
		_box(1102,31,144,61,PANEL)
		_text(1116,67,"A",23,AMBER,-1,TITLE)
		_text(1150,73,_clock(ceilf(s.timer)),34,CORAL if s.timer <= 10 else LIGHT,-1,TITLE)
	elif s.phase == "B":
		_pill(1177,60,"LIGNE  B",AMBER)
	else:
		_pill(1177,60,b.hint("[pause]   Pause"),DIM,15)
	if b.assist:
		_box(34,80,164,37,PANEL)
		_text(52,104,"BRUIT",14,DIM)
		for j in 12:
			_box(112+j*6,105-j,4,4+j,AMBER if s.noise > j else BAR)
	for a in s.agents:
		if a.state == "disabled" or (a.gauge < 1 and a.state == "patrol"):
			continue
		var point: Vector2 = street.project(a.x,a.y+2.25)
		if point.x < -10 or point.x > 1290:
			continue
		var color := CORAL if a.state == "chase" else AMBER
		var state: String = {"investigate":"?", "chase":"!", "search":"…"}.get(a.state,"")
		_box(point.x-27,point.y-1,54,6,PANEL)
		_box(point.x-26,point.y,52*a.gauge/100.0,4,color)
		if state:
			_box(point.x-11,point.y-28,22,25,PANEL)
			_text(point.x-11,point.y-9,state,20,color,22)
	if b.assist and audio.hint:
		_pill(638,109,audio.hint,LIGHT,16)
	if s.get("note_left",0.) > 0.:
		var latest: String = s.found.back()
		_pill(639,54,"+   "+Dossier.Archive.NOTES[latest].title+"    "+str(s.found.size())+"/4",AMBER,16)
	if s.p.hidden:
		var spot: Vector2 = street.project(s.p.x,s.p.y+2.0)
		_pill(spot.x,spot.y,"À COUVERT",DIM,14)
	if s.prompt:
		var hint := b.hint(s.prompt)
		var font_size := 19
		if BODY.get_string_size(hint,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x > 1180:
			font_size = 15
		_pill(640,577,hint,AMBER,font_size)
