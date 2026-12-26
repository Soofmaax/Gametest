extends RefCounted

# Repère de dessin commun aux touches de Pause et à la consigne de l’Opérateur.
# Les labels passent tous par les affectations courantes, y compris après remappage.
const ROWS := [
	["left+right","Marcher"],
	["jump","Sauter ou grimper"],
	["run","Courir (maintenir)"],
	["crouch","S’accroupir (maintenir)"],
	["up+down","Prendre l’échelle"],
	["use","Agir ou décrocher"],
	["pause","Pause"]
]

static func caption(ui, message: String) -> String:
	return ui.touch.tokens(message) if ui.mobile else ui.b.hint(message)

static func label(ui, id: String) -> String:
	return ui.touch.LABELS.get(id, "") if ui.mobile else ui.b.action_label(id)

static func lines(ui, text: String, width: float, size: int) -> Array[String]:
	var result: Array[String] = [""]
	for word in text.split(" ",false):
		var next := word if result[-1].is_empty() else result[-1]+" "+word
		if ui.BODY.get_string_size(next,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x > width:
			result.append(word)
		else:
			result[-1] = next
	return result

static func keycaps(ui, action: String, area: Rect2, together: bool):
	var ids := action.split("+",false)
	if ids.is_empty():
		return
	var gap := 31 if together else 12
	var limit := (area.size.x-gap*(ids.size()-1))/ids.size()
	var width := 0.
	var sizes := []
	var labels := []
	for id in ids:
		var text := label(ui,id)
		var size := 34 if text in ["←","→","↓","↑","Ⅱ"] else 23
		var length: float = ui.BODY.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
		if length > limit-14.:
			size = floori(size*(limit-14.)/length)
			length = limit-14.
		sizes.append(size)
		labels.append(text)
		width = maxf(width,length+14.)
	width = maxf(width,107. if together else 53.)
	var center_y := area.get_center().y
	var x := area.get_center().x - .5*(width*ids.size()+gap*(ids.size()-1))
	var style := StyleBoxFlat.new()
	style.bg_color = Color("ffc06e")
	style.border_color = Color("b3753c")
	style.border_width_bottom = 4
	style.set_corner_radius_all(7 if not ui.b.joy or ui.mobile else 23)
	for i in ids.size():
		if together and i > 0:
			ui._text(x-gap,center_y+8,"+",24,ui.LIGHT,gap)
		ui.canvas.draw_style_box(style,Rect2(x,center_y-25,width,50))
		ui._text(x,center_y-2+sizes[i]*.32,labels[i],sizes[i],ui.INK,width)
		if together:
			var verb := "Maintiens"
			if ids[i] in ["jump","use"]:
				verb = "Touche" if ui.mobile else "Appuie"
			ui._text(x+width/2.-60,center_y-39,verb,20,ui.DIM,120)
		x += width + gap

static func pause(ui):
	var practice: bool = ui.s.get("practice",false)
	var title := "ENTRAÎNEMENT" if practice else "PAUSE"
	ui._text(82,88,title,56,ui.LIGHT,-1,ui.TITLE)
	var goal: String = ui.s.goal
	var size := 25
	while ui.BODY.get_string_size(goal,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x > 1100 and size > 17:
		size -= 1
	ui._text(84,133,goal,size,ui.AMBER)
	ui._box(614,165,592,513,Color("071216ef"))
	ui._text(644,209,"COMMANDES",27,ui.LIGHT,-1,ui.TITLE)
	var input := "TACTILE" if ui.mobile else ("MANETTE" if ui.b.joy else "CLAVIER")
	ui._text(990,207,input,19,ui.DIM,180)
	for i in ROWS.size():
		var y := 260+i*63
		ui._box(636,y-32,548,1,ui.BAR)
		keycaps(ui,ROWS[i][0],Rect2(629,y-25,274,50),false)
		ui._text(917,y+7,ROWS[i][1],23,ui.LIGHT)

static func lesson(ui, task: Dictionary):
	var panel := Rect2(36,25,1090,131)
	ui.canvas.draw_rect(panel,Color("071216f2"))
	var inset := 303 if task.action else 25
	if task.action:
		keycaps(ui,task.action,Rect2(48,74,275,63),true)
	ui._text(36+inset,62,"OPÉRATEUR    /    INITIATION   %02d sur %02d" % [task.step,task.total],20,ui.AMBER)
	var step_size: float = 287./task.total
	for n in task.total:
		ui._box(811+n*step_size,50,step_size-4,6,ui.AMBER if n<task.step else ui.BAR)
	var msg := caption(ui,task.text)
	var size := 28
	var rows := lines(ui,msg,1062-inset,size)
	while rows.size()>2 and size>18:
		size -= 1
		rows = lines(ui,msg,1062-inset,size)
	for i in rows.size():
		ui._text(36+inset,114-(rows.size()-1)*17+i*34,rows[i],size,ui.LIGHT)

static func tip(ui, text: String):
	var msg := caption(ui,text)
	var rows := lines(ui,msg,796,24)
	var h := 49+30*rows.size()
	ui._box(225,85,830,h,ui.PANEL)
	ui._text(240,110,"OPÉRATEUR",17,ui.AMBER)
	for i in rows.size():
		ui._text(240,140+30*i,rows[i],24,ui.LIGHT)

static func capture(ui, reason: String):
	ui._box(0,0,1280,720,Color("060e13dc"))
	ui._text(0,312,"INTERCEPTÉ",66,ui.CORAL,1280,ui.TITLE)
	var rows := lines(ui,reason,1030,28)
	for i in rows.size():
		ui._text(0,377+i*38,rows[i],28,ui.LIGHT,1280)
