extends RefCounted

# Repère de jeu logique. Le viewport gère les bandes sur les écrans larges.
const FRAME := Rect2(0,0,1280,720)
const CENTERS := {
	"left":Vector2(75,588), "right":Vector2(273,588),
	"up":Vector2(174,517), "down":Vector2(174,652),
	"run":Vector2(1045,546), "crouch":Vector2(1191,546),
	"jump":Vector2(1045,648), "use":Vector2(1191,648),
	"pause":Vector2(1208,68)
}
const LABELS := {
	"left":"←", "right":"→", "up":"↑", "down":"↓", "pause":"Ⅱ",
	"run":"Courir", "crouch":"Accroupi", "jump":"Saut", "use":"Agir"
}
var matrix := Transform2D.IDENTITY
var normal := StyleBoxFlat.new()
var pressed := StyleBoxFlat.new()
var suggested := StyleBoxFlat.new()
var fingers := {}
var sprint := {}
var taps := {}

func _init():
	for style in [normal, pressed]:
		style.set_corner_radius_all(20)
		style.set_border_width_all(2)
	normal.bg_color = Color("071116d5")
	normal.border_color = Color("ffcd8990")
	pressed.bg_color = Color("ffc06e")
	pressed.border_color = Color("f1eee4")
	suggested.set_corner_radius_all(20)
	suggested.set_border_width_all(5)
	suggested.bg_color = Color("673812f2")
	suggested.border_color = Color("ffcb73")

func fit(safe: Rect2):
	var area := FRAME.intersection(safe)
	if not area.has_area():
		area = FRAME
	var ratio := area.size / FRAME.size
	matrix = Transform2D.IDENTITY.scaled(Vector2.ONE*minf(ratio.x,ratio.y))
	matrix.origin = area.get_center()-matrix*FRAME.get_center()

func resize(viewport: Viewport):
	if OS.has_feature("android"):
		var safe := Rect2(DisplayServer.get_display_safe_area())
		fit(viewport.get_screen_transform().affine_inverse()*safe)

func center(id: String) -> Vector2:
	return matrix*CENTERS[id]

func bounds(id: String) -> Rect2:
	var size := Vector2(138,94) if id in ["run","crouch","jump","use"] else Vector2(100,104)
	return Rect2(CENTERS[id]-size/2.,size)

func held(id: String) -> bool:
	return (id == "run" and not sprint.is_empty()) or fingers.values().has(id)

func release():
	fingers.clear()
	sprint.clear()
	taps.clear()

func handle(e: InputEvent) -> bool:
	var start := e is InputEventScreenTouch
	if start and (not e.pressed or e.canceled):
		fingers.erase(e.index)
		sprint.erase(e.index)
		return false
	if not start and not fingers.has(e.index):
		return false
	var position: Vector2 = matrix.affine_inverse()*e.position
	var hit := ""
	for id in CENTERS:
		if bounds(id).has_point(position):
			hit = id
			break
	if hit == "pause" and start:
		return true
	# À deux pouces, descendre de Courir vers Saut sans casser l’élan.
	# La bande entre les deux touches reste active pendant le glissement.
	if hit == "run":
		sprint[e.index] = true
	elif start or not bounds("run").merge(bounds("jump")).has_point(position):
		sprint.erase(e.index)
	if not start and fingers[e.index] == hit:
		return false
	fingers[e.index] = hit
	if hit in ["jump","use"]:
		taps[hit] = true
	return false

func apply(actions: Dictionary):
	if held("left") or held("right"):
		actions.axis = float(held("right")) - float(held("left"))
	for id in ["up","down","run","crouch"]:
		actions[id] = actions[id] or held(id)
	for id in taps:
		actions[id] = true
	taps.clear()

func hint(text: String) -> String:
	if text.begins_with("[left]"):
		return "←  →   Marcher     •     Maintenir Courir"
	text = text.replace("[use]   ", "Agir   •   ").replace("   ·   Indice facultatif","   ·   Indice")
	return tokens(text)

func tokens(text: String) -> String:
	for id in LABELS:
		text = text.replace("["+id+"]", LABELS[id])
	return text

func draw(ui):
	var task: Dictionary = ui.s.get("lesson",{})
	var focus: PackedStringArray = task.get("action","").split("+",false)
	for id in CENTERS:
		var r := bounds(id).grow(-3)
		var active := held(id)
		var style := suggested if id in focus else normal
		ui.canvas.draw_style_box(pressed if active else style,r)
		if id == "pause":
			for x in [-12,4]:
				ui.canvas.draw_rect(Rect2(r.get_center()+Vector2(x,-16),Vector2(8,32)),ui.LIGHT)
			continue
		var size := 44 if id in ["left","right","up","down"] else 24
		var text: String = LABELS[id]
		ui._text(r.position.x,r.get_center().y+size*.33,text,size,ui.INK if active else ui.LIGHT,r.size.x)

func menu(page: String, mode: String) -> Rect2:
	match page:
		"config": return Rect2(82,110,641,58)
		"archive": return Rect2(82,210,387,61)
		"help": return Rect2(82,566,449,80)
		"sky": return Rect2(82,450,368,80)
		"confirm": return Rect2(82,310,515,80)
	match mode:
		"title": return Rect2(82,296,468,56)
		"won": return Rect2(82,268,545,66)
	return Rect2(82,165,507,57)

func caption(ui,text: String,speaker: String):
	var lines := [""]
	var width := 622 if ui.mode == "play" else 980
	for word in text.split(" "):
		var next := word if not lines[-1] else "%s %s" % [lines[-1],word]
		if ui.BODY.get_string_size(next,HORIZONTAL_ALIGNMENT_LEFT,-1,24).x > width:
			lines.append(word)
		else:
			lines[-1] = next
	var y := 680-(lines.size()-1)*30
	ui._box(630-width/2,y-56,width+20,74+(lines.size()-1)*30,ui.PANEL)
	ui._text(0,y-31,speaker,19,ui.AMBER,1280)
	for i in lines.size():
		ui._text(0,y+i*30,lines[i],24,ui.LIGHT,1280)
