extends SceneTree
## Chaque changement de commande passe par Input et l'InputMap du jeu.
## Exécuter avec --fixed-fps 60 pour accélérer sans changer le pas physique.
const Pilot = preload("res://game/pilot.gd")
const Binding = preload("res://ui/bindings.gd")
var b := Binding.new()
var held := {}

func send(code: int, pressed: bool):
	if held.get(code,false) == pressed:
		return
	held[code] = pressed
	if code > 0:
		var e := InputEventKey.new()
		e.keycode = code
		e.pressed = pressed
		Input.parse_input_event(e)
	elif code <= -100:
		var e := InputEventJoypadMotion.new()
		e.axis = (-code-100)>>1
		e.axis_value = (1. if -code%2 else -1.) if pressed else 0.
		Input.parse_input_event(e)
	else:
		var e := InputEventJoypadButton.new()
		e.button_index = -code-1
		e.pressed = pressed
		Input.parse_input_event(e)

func send_all(c: Dictionary, pad: bool):
	var codes := b.pad if pad else b.keys
	var pressed := [c.axis<0,c.axis>0,c.up,c.down,c.jump,c.run,c.crouch,c.use]
	for down in [false,true]:
		for i in pressed.size():
			if down == pressed[i]:
				send(codes[i],down)
	Input.flush_buffered_events()

func _initialize():
	go.call_deferred()

func go():
	b.install()
	for pad in [false,true]:
		for line in ["A","B"]:
			for high in [true,false]:
				var s := Pilot.D.create()
				var pilot := Pilot.new()
				for i in 420*60:
					var requested := pilot.drive(s,high,line)
					send_all(requested,pad)
					await physics_frame
					var actual := b.controls()
					if actual != requested:
						print("Entrée inattendue à ", i, " ",actual, " pour ",requested)
						quit(1)
						return
					var mode := Pilot.D.tick(s,actual,Pilot.STEP)
					s.events.clear()
					if mode != "play":
						break
				if s.line != line:
					print("Échec à ",s.p.x)
					quit(1)
					return
				print("OK ", "manette" if pad else "clavier", " ",line," toit=", high)
				send_all(Pilot.D.IDLE,pad)
				await physics_frame
	quit()
