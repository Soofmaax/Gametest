extends RefCounted

# Codes de touche Godot, boutons -(index+1), axes signés -(100+2*index+sens).
const ACTIONS := ["left", "right", "up", "down", "jump", "run", "crouch", "use", "pause"]
const LABELS := ["Gauche", "Droite", "Monter", "Descendre", "Sauter / grimper",
	"Courir", "S’accroupir", "Interagir", "Pause"]
const KEYS := [KEY_Q, KEY_D, KEY_Z, KEY_S, KEY_SPACE, KEY_SHIFT, KEY_CTRL, KEY_E, KEY_ESCAPE]
const PAD := [-100, -101, -102, -103, -1, -111, -2, -3, -7]
const BUTTONS := ["A", "B", "X", "Y", "Retour", "Guide", "Start", "LS", "RS",
	"LB", "RB", "Haut", "Bas", "Gauche", "Droite"]
const AXES := ["Stick G ←", "Stick G →", "Stick G ↑", "Stick G ↓",
	"Stick D ←", "Stick D →", "Stick D ↑", "Stick D ↓", "LT−", "LT", "RT−", "RT"]

var profile := "user://controls.cfg"
var keys := KEYS.duplicate()
var pad := PAD.duplicate()
var french := true
var assist := false
var tutorial := true
var help_enabled := true
var reduced := false
var subtitles := true
var sound := true
var downpour := false
var stereo := true
var joy := false
var low_quality := true
var mobile := false

func options() -> Array:
	var result := ["tutorial", "help_enabled", "assist", "reduced", "subtitles", "sound", "downpour", "stereo", "french", "keys", "pad"]
	if mobile:
		result.append("low_quality")
	return result

func load_settings():
	var cfg := ConfigFile.new()
	if cfg.load(profile) == OK:
		for option in options():
			var v = cfg.get_value("options", option, get(option))
			if typeof(v) != typeof(get(option)):
				continue
			if v is Array and (v.size() != ACTIONS.size() or not v.all(func(x): return x is int)):
				continue
			set(option, v)
	install()

func save():
	var cfg := ConfigFile.new()
	for option in options():
		cfg.set_value("options", option, get(option))
	cfg.save(profile)

func install():
	for i in ACTIONS.size():
		var action: String = "runner_" + ACTIONS[i]
		if not InputMap.has_action(action):
			InputMap.add_action(action, 0.4)
		InputMap.action_erase_events(action)
		var k := InputEventKey.new()
		k.keycode = keys[i]
		InputMap.action_add_event(action, k)
		# Tolérer les deux dispositions de clavier avec les préréglages.
		if i in [0,2] and keys[i] == KEYS[i]:
			var alternate := InputEventKey.new()
			alternate.keycode = KEY_A if i == 0 else KEY_W
			if alternate.keycode not in keys:
				InputMap.action_add_event(action, alternate)
		var code: int = -pad[i] - 1
		if code >= 99:
			var a := InputEventJoypadMotion.new()
			a.axis = (code-99) >> 1
			a.axis_value = 1.0 if code % 2 == 0 else -1.0
			InputMap.action_add_event(action, a)
		else:
			var b := InputEventJoypadButton.new()
			b.button_index = code
			InputMap.action_add_event(action, b)

func assign(i: int, code: int):
	# Échanger en cas de doublon pour garder toutes les actions accessibles.
	var list := keys if code > 0 else pad
	var j := list.find(code)
	if j >= 0:
		list[j] = list[i]
	list[i] = code
	install()
	save()

func defaults(azerty: bool):
	keys = KEYS.duplicate()
	pad = PAD.duplicate()
	french = azerty
	if not french:
		keys[0] = KEY_A
		keys[2] = KEY_W
	install()
	save()

func code_of(event: InputEvent) -> int:
	if event is InputEventKey and event.pressed and not event.echo:
		return event.keycode
	if event is InputEventJoypadButton and event.pressed:
		return -event.button_index - 1
	if event is InputEventJoypadMotion and absf(event.axis_value) > 0.7:
		return -100 - 2*event.axis - int(event.axis_value > 0)
	return 0

func label(code: int) -> String:
	if code > 0:
		match code:
			KEY_SPACE: return "Espace"
			KEY_SHIFT: return "Maj"
			KEY_ESCAPE: return "Échap"
			KEY_ENTER: return "Entrée"
		return OS.get_keycode_string(code)
	if code <= -100:
		return AXES[-100-code] if -100-code < AXES.size() else "Axe %d" % (-100-code)
	return BUTTONS[-code-1] if -code-1 < BUTTONS.size() else "Bouton %d" % -code

func action_label(action: String) -> String:
	var i := ACTIONS.find(action)
	if i < 0:
		return ""
	return label(pad[i] if joy else keys[i])

func hint(text: String) -> String:
	for action in ACTIONS:
		text = text.replace("["+action+"]", "["+action_label(action)+"]")
	return text

func controls() -> Dictionary:
	return {
		"axis": Input.get_axis("runner_left", "runner_right"),
		"up": Input.is_action_pressed("runner_up"),
		"down": Input.is_action_pressed("runner_down"),
		"jump": Input.is_action_just_pressed("runner_jump"),
		"run": Input.is_action_pressed("runner_run"),
		"crouch": Input.is_action_pressed("runner_crouch"),
		"use": Input.is_action_just_pressed("runner_use"),
	}
