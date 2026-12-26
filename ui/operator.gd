extends Node

const CUES := {
	"step": ["step", -16, 1.0], "run": ["step", -11, 0.88], "boots": ["step", -4, 0.63],
	"land": ["thud", -10, 1.0], "jump": ["step", -18, 1.25], "can": ["metal", -11, 1.55],
	"glass": ["glass", -10, 1.0], "metal": ["metal", -11, 1.0], "cart": ["metal", -11, 0.38],
	"buzz": ["buzz", -15, 1.0], "ring": ["phone", -14, 1.0], "gate": ["door", -9, 0.39],
	"door": ["door", -10, 1.0], "pickup": ["click", -8, 0.65], "checkpoint": ["click", -9, 1.3],
	"alert": ["buzz", -9, 0.65], "caught": ["thud", -3, 0.4], "answer": ["click", -7, 0.36],
	"click": ["click", -14, 1.0]
}
var effects: Array[AudioStreamPlayer] = []
var rain := AudioStreamPlayer.new()
var voice := AudioStreamPlayer.new()
var streams := {}
var last_line := ""
var last_time := 0.0
var muted := false
var previous_mode := ""

func _ready():
	for cue in CUES.values():
		var id: String = cue[0]
		streams[id] = load("res://ui/audio/"+id+".ogg")
	for i in 12:
		var player := AudioStreamPlayer.new()
		effects.append(player)
		add_child(player)
	add_child(voice)
	add_child(rain)
	rain.stream = load("res://ui/audio/rain.ogg")
	rain.stream.loop = true
	rain.volume_db = -22
	voice.volume_db = -7
	rain.play()

func cue(event: String):
	if muted or not CUES.has(event):
		return
	var spec = CUES[event]
	var player = effects.pop_front()
	effects.append(player)
	player.stream = streams[spec[0]]
	player.volume_db = spec[1]
	player.pitch_scale = spec[2]
	player.play()

func sync(mode: String, s: Dictionary, sound: bool):
	muted = not sound
	rain.stream_paused = muted
	var paused := mode == "pause"
	var line: String = s.radio if mode in ["play", "pause", "won"] and s.radio_left > 0 else ""
	if line != last_line or last_time > s.time or (not sound and voice.playing):
		voice.stop()
		if line != "" and sound:
			voice.stream = load("res://ui/audio/voice_"+line+".ogg")
			var offset: float = maxf(0, (10.0 if line == "final" else 6.0) - s.radio_left)
			if offset < voice.stream.get_length():
				voice.play(offset)
		last_line = line if sound else ""
	voice.stream_paused = paused
	for player in effects:
		if muted or (mode == "title" and previous_mode != mode) or s.time < last_time:
			player.stop()
		player.stream_paused = paused
	if not paused:
		for event in s.events:
			cue(event)
	last_time = s.time
	previous_mode = mode
