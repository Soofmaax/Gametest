extends SceneTree

const Director = preload("res://game/director.gd")
const Operator = preload("res://ui/operator.gd")
var mixer := Operator.new()
var capture := AudioEffectCapture.new()

func _initialize():
	verify.call_deferred()

# Le pilote Dummy de Godot exécute le même mixage sans matériel.
func impulse(dx: float) -> Vector2:
	capture.clear_buffer()
	mixer.cue("step",dx)
	await create_timer(.37).timeout
	var samples := capture.get_buffer(capture.get_frames_available())
	var energy := Vector2.ZERO
	for frame in samples:
		energy += frame*frame
	assert(energy.length() > .001)
	return energy

func verify():
	var bus_count := AudioServer.bus_count
	root.add_child(mixer)
	capture.buffer_length = .5
	AudioServer.add_bus_effect(0,capture)
	var left := await impulse(-8.)
	var right := await impulse(8.)
	mixer.pan_strength = 0.
	var center := await impulse(8.)
	print("Énergies stéréo G/D/mono ",left,", ",right,", ",center)
	assert(left.x > left.y*2 and right.y > right.x*2)
	assert(absf(center.x-center.y) < .001*center.x)
	AudioServer.remove_bus_effect(0, AudioServer.get_bus_effect_count(0)-1)
	mixer.pan_strength = 1.

	for id in Operator.Lines.TEXT:
		var duration: float = mixer._track("voice_"+id).get_length()
		var limit: float = {"final":10., "module":4.15}.get(id,6.)
		assert(duration > 0.5 and duration < limit)
	var s := Director.create()
	s.rain = false
	s.radio_left = 0.
	s.p.x = 197.
	s.events = ["neighbor"]
	var untouched := s.duplicate(true)
	mixer.sync("play",s,true)
	assert(s == untouched)
	assert(mixer.bed.stream.resource_path.ends_with("/dry.ogg"))
	assert(mixer.civil_id == "neighbor" and mixer.neighbors.playing)
	s.events.clear()
	mixer.sync("pause",s,true)
	var before := mixer.civil_left
	mixer._process(.5)
	assert(mixer.civil_left == before)
	mixer.sync("play",s,true)
	mixer._process(4.)
	assert(mixer.civil_id == "reply")
	Director.say(s,"module")
	s.events = ["pickup"]
	mixer.sync("play",s,true)
	assert(mixer.civil_id == "" and mixer.voice.playing)
	assert(mixer.voice.stream.get_length() < 4.15)
	assert("Relais" in mixer.hint)
	s.time += 2.
	s.events = ["boots","metal"]
	mixer.sync("play",s,false)
	assert("→" in mixer.hint and "précipités" in mixer.hint)
	assert(mixer.voice.volume_linear == 0.)
	s.time += 2.
	s.events = ["can"]
	s.can_x = s.p.x - 8.
	mixer.sync("play",s,true)
	assert("←" in mixer.hint and "canette" in mixer.hint)
	s.time += 2.
	s.events = ["ring"]
	s.phase = "A"
	s.rain = true
	mixer.sync("play",s,true)
	assert("←" in mixer.hint and "sonneries" in mixer.hint)
	assert(mixer.bed.stream.resource_path.ends_with("/rain.ogg"))
	mixer.listen("bulletin")
	s.events.clear()
	mixer.sync("pause",s,true)
	assert(mixer.civil_id == "bulletin" and mixer.civil.playing and not mixer.civil.stream_paused)
	mixer._process(6.)
	assert(mixer.civil_id == "")
	mixer.queue_free()
	await process_frame
	await create_timer(.2).timeout
	assert(AudioServer.bus_count == bus_count)
	print("OK · mixage, dialogues facultatifs, relais, repères, météo, état intact")
	quit()
