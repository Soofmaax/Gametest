extends Node

const CUES := {
	"step": ["step", -16, 1.0], "run": ["step", -11, 0.88], "boots": ["hurry", -7, 1.0], "relay": ["relay", -13, 1.0],
	"land": ["thud", -10, 1.0], "jump": ["step", -18, 1.25], "can": ["metal", -11, 1.55],
	"glass": ["glass", -10, 1.0], "metal": ["metal", -11, 1.0], "cart": ["metal", -11, 0.38],
	"buzz": ["buzz", -15, 1.0], "ring": ["phone", -14, 1.0], "gate": ["door", -9, 0.39],
	"door": ["door", -10, 1.0], "pickup": ["click", -8, 0.65], "checkpoint": ["click", -9, 1.3],
	"alert": ["buzz", -9, 0.65], "caught": ["thud", -3, 0.4], "answer": ["click", -7, 0.36],
	"click": ["click", -14, 1.0]
}

const Street = preload("res://game/water_street.gd")
const Lines = preload("res://ui/lines.gd")
const CAPTIONS := {
	"boots":"Pas précipités sur le métal", "relay":"Relais sous tension",
	"ring":"Trois sonneries", "gate":"Ouverture de grille", "can":"Impact de canette",
	"buzz":"Grésillement", "metal":"Métal", "glass":"Verre brisé", "alert":"Poursuite"
}
const NEIGHBORS := 197.
const RADIO := 120.
const PANS := [-.76, -.34, .34, .76]
var pan_strength := 1.0:
	set(value):
		pan_strength = clampf(value, 0, 1)
		for i in panners.size():
			panners[i].pan = PANS[i]*pan_strength
var ambience_db := 0.
var fx_db := 0.
var effects: Array[AudioStreamPlayer] = []
var buses: Array[StringName] = []
var panners: Array[AudioEffectPanner] = []
var bed := AudioStreamPlayer.new()
var neighbors := AudioStreamPlayer.new()
var tuning := AudioStreamPlayer.new()
var voice := AudioStreamPlayer.new()
var civil := AudioStreamPlayer.new()
var streams := {}
var last_line := ""
var last_time := 0.0
var muted := false
var previous_mode := ""
var hint := ""
var hint_until := 0.
var hint_priority := 0
var civil_id := ""
var civil_left := 0.
var pending := ""
var replay := false
var listener_x := 0.

func _ready():
	# Quatre panoramiques partagés par les bruitages et les voix de rue.
	for pan in PANS:
		var i := AudioServer.bus_count
		AudioServer.add_bus()
		AudioServer.set_bus_name(i, "Blackout_%d_%d" % [get_instance_id(),i])
		var fx := AudioEffectPanner.new()
		fx.pan = pan*pan_strength
		AudioServer.add_bus_effect(i, fx)
		buses.append(AudioServer.get_bus_name(i))
		panners.append(fx)
	for spec in CUES.values():
		_track(spec[0])
	for i in 12:
		var player := AudioStreamPlayer.new()
		effects.append(player)
		add_child(player)
	for player in [voice,civil,bed,neighbors,tuning]:
		add_child(player)
	voice.volume_db = -7

func _exit_tree():
	for bus in buses:
		var idx := AudioServer.get_bus_index(bus)
		if idx > 0:
			AudioServer.remove_bus(idx)

func _track(id: String) -> AudioStream:
	if id not in streams:
		streams[id] = load("res://ui/audio/"+id+".ogg")
	return streams[id]

func _route(dx: float) -> StringName:
	if absf(dx) < 1.0 or is_zero_approx(pan_strength):
		return &"Master"
	if dx < 0:
		return buses[0 if dx < -5. else 1]
	return buses[3 if dx > 5. else 2]

func cue(event: String, dx := 0.):
	if muted or not CUES.has(event):
		return
	var spec = CUES[event]
	var player = effects.pop_front()
	effects.append(player)
	player.stream = streams[spec[0]]
	player.bus = _route(dx)
	# Les alertes lointaines restent audibles, comme un report dans l'écouteur.
	player.volume_db = spec[1] + fx_db - minf(absf(dx)*.5, 6.)
	player.pitch_scale = spec[2]
	player.play()

func _loop(player: AudioStreamPlayer, id: String, level: float, dx := 0.):
	var distance := absf(dx)
	if muted or distance >= 22.:
		player.stream_paused = true
		return
	var track := _track(id)
	if player.stream != track:
		player.stream = track
		player.stream.loop = true
		player.play()
	player.bus = _route(dx)
	player.stream_paused = false
	player.volume_db = level + ambience_db - distance*1.35

func _atmosphere(s: Dictionary):
	var duck := -5. if last_line or civil_id else 0.
	var wet: bool = s.get("rain", true)
	_loop(bed,"rain" if wet else "dry",(-22. if wet else -29.)+duck)
	_loop(neighbors,"voices",-19.+duck,NEIGHBORS-listener_x)
	_loop(tuning,"static",-25.+duck,RADIO-listener_x)

func _offset(event: String, s: Dictionary) -> float:
	match event:
		"ring": return (Street.COURT if s.phase == "A" else Street.ARCH) - listener_x
		"can": return s.get("can_x",listener_x) - listener_x
		"gate": return Street.Nav.GATE - listener_x
		"relay": return Street.MAIN - listener_x
		"boots": return 5.2 # Ombre projetée par le décor au retour.
		"buzz":
			var dx := INF
			for obj in s.get("objects",[]):
				if obj.kind == "lamp" and obj.warning and absf(obj.x-listener_x) < absf(dx):
					dx = obj.x-listener_x
			return dx if is_finite(dx) else 0.
		"alert":
			for agent in s.agents:
				if agent.state == "chase":
					return agent.x-listener_x
	return 0.

func _event(event: String, s: Dictionary):
	if event in Lines.SPEAKER:
		pending = event
		return
	var dx := _offset(event,s)
	cue(event,dx)
	if event not in CAPTIONS:
		return
	# Même indication lorsque le son est coupé. Les pas de l'Agent priment
	# sur les bruits de surface du joueur.
	var priority := 2 if event in ["boots","alert","ring","gate","buzz"] else 1
	if priority >= hint_priority:
		hint = CAPTIONS[event]
		if event == "ring":
			hint += "  ·  " + s.phase
		if dx <= -1.:
			hint = "←  " + hint
		elif dx >= 1.:
			hint += "  →"
		hint_until = s.time + (.8 if priority == 1 else 1.65)
		hint_priority = priority

func _operator(line: String, s: Dictionary):
	if line != last_line or last_time > s.time:
		voice.stop()
		if line != "":
			voice.stream = _track("voice_"+line)
			var offset: float = 0. if line.begins_with("learn") else maxf(0, (10.0 if line == "final" else 6.0) - s.radio_left)
			if offset < voice.stream.get_length():
				voice.play(offset)
		last_line = line

# Réécoute explicite dans le dossier. Le dialogue de rue ne modifie jamais
# les bruits de simulation, le chrono ou la sauvegarde.
func listen(id: String):
	pending = ""
	replay = id != ""
	_speak(id)

func _speak(id: String):
	civil.stop()
	civil_id = id
	civil_left = 0.
	if not id:
		replay = false
		return
	civil.stream = _track("voice_"+id)
	civil_left = civil.stream.get_length() + .4
	civil.play()

func _dialogue(mode: String, s: Dictionary):
	if not replay:
		if mode in ["caught","title","won"] or s.time < last_time:
			if civil_id or pending:
				listen("")
		elif mode == "play":
			var speaking := last_line != "" and voice.playing
			if speaking and civil_id:
				_speak("")
			if pending and not speaking:
				_speak(pending)
				pending = ""
	var dx := 0. if replay else (RADIO if civil_id == "bulletin" else NEIGHBORS)-listener_x
	civil.bus = _route(dx)
	civil.volume_linear = 0. if muted else db_to_linear(-8. - minf(absf(dx), 9.))
	civil.stream_paused = mode == "pause" and not replay
	voice.volume_linear = 0. if muted else db_to_linear(-7.)
	voice.stream_paused = mode == "pause" or replay

func _process(delta: float):
	# Horloge de lecture indépendante de la voix, y compris sans sortie audio.
	if civil_id and not civil.stream_paused:
		civil_left -= delta
		if civil_left <= 0.:
			_speak("reply" if civil_id == "neighbor" else "")

func sync(mode: String, s: Dictionary, sound: bool):
	muted = not sound
	listener_x = s.p.x
	var paused := mode == "pause"
	var line: String = s.radio if mode in ["play", "pause", "won"] and s.radio_left > 0 else ""
	if s.get("lesson",{}) and mode in ["play","pause"]:
		line = "learn%d" % s.lesson.step
	var resetting: bool = s.time < last_time or (mode == "title" and previous_mode != mode)
	if resetting or s.time > hint_until:
		hint_priority = 0
		hint = ""
	for player in effects:
		if muted or resetting:
			player.stop()
		player.stream_paused = paused
	if not paused:
		for event in s.events:
			_event(event,s)
		if "pickup" in s.events and s.radio == "module" and last_line != "module":
			_event("relay",s)
	_operator(line,s)
	_dialogue(mode,s)
	_atmosphere(s)
	last_time = s.time
	previous_mode = mode
