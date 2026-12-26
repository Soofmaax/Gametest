extends RefCounted

const Archive = preload("res://game/archives.gd")
const HEADING := "Ce qui s’est réellement passé"
const SKY := "Le ciel de DUMBO"
const FACTS := [
	["14 AOÛT 2003   /   VERS 16 H 11","Une panne de grande ampleur touche le nord-est des États-Unis et le Canada. À New York, elle commence dans l’après-midi. L’heure de réalimentation de cette rue reste inconnue."],
	["WATER STREET   /   QUARTIER INDUSTRIEL","Sous le Manhattan Bridge, l’arche servait au travail et au stockage du métal. En 2003, elle était fermée au public."],
	["FICTION   /   23 H 00","Notre organisation profite de la panne. Les Agents, le module, le réseau sur batteries, les téléphones et la pendule d’atelier sont inventés."]
]

static func entries(s: Dictionary) -> Array:
	var result := ["La panne de 2003",SKY]
	for id in Archive.NOTES:
		result.append(Archive.NOTES[id].title if id in s.get("found",[]) else "—   Indice non découvert")
	result.append("Retour")
	return result

static func paragraph(ui, y: float, words: String, size := 18) -> void:
	var row := ""
	for word in words.split(" "):
		var next := word if row.is_empty() else row+" "+word
		if ui.BODY.get_string_size(next,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x > 630:
			ui._text(527,y,row,size,ui.LIGHT)
			y += 26
			row = word
		else:
			row = next
	ui._text(527,y,row,size,ui.LIGHT)

static func page(ui) -> void:
	ui._box(0,0,1280,720,Color("061014f6"))
	ui._badge("ARCHIVES    /    BROOKLYN     +     %d SUR 4" % ui.s.get("found",[]).size())
	ui._text(82,176,HEADING.to_upper(),52,ui.LIGHT,-1,ui.TITLE)
	ui._box(483,207,720,423,Color("10232a"))
	if ui.index in [0,6]:
		for i in FACTS.size():
			var y := 244 + i*121
			ui._text(527,y,FACTS[i][0],15,ui.AMBER)
			paragraph(ui,y+29,FACTS[i][1],17)
		ui._text(527,603,"Sources    US DOT  ·  données de coupures NY  ·  NYC DOT, 2008",15,ui.DIM)
	elif ui.index == 1:
		sky(ui,Vector2(490,212))
	else:
		var id: String = Archive.NOTES.keys()[ui.index-2]
		if not id in ui.s.get("found",[]):
			ui._text(527,289,"TRACE MANQUANTE",32,ui.DIM,-1,ui.TITLE)
			paragraph(ui,346,"En reprenant la mission, observez les détails de la rue. Les indices sont facultatifs et n’ont aucun effet sur la traque.")
			return
		var note: Dictionary = Archive.NOTES[id]
		ui._text(527,257,note.date+"    /    "+note.certainty.to_upper(),16,ui.AMBER)
		ui._text(527,318,note.title.to_upper(),38,ui.LIGHT,-1,ui.TITLE)
		paragraph(ui,366,note.text)
		ui._text(527,525,note.source,16,ui.DIM)
		if note.sound:
			ui._text(527,565,("Toucher le titre" if ui.mobile else ("A" if ui.b.joy else "Entrée"))+"    /    Réécouter la scène fictive",17,ui.AMBER)

# Projection azimut / hauteur, 14 px par degré. Les disques sont agrandis
# pour la lecture. La silhouette urbaine, les fenêtres et les étoiles sont libres.
static func sky(ui, origin: Vector2):
	var c: Control = ui.canvas
	var rng := RandomNumberGenerator.new()
	rng.seed = 14082003
	for i in 200:
		var color := Color("061220").lerp(Color("76483c"),pow(i/200.,3.))
		c.draw_rect(Rect2(origin+Vector2(0,i*2),Vector2(706,2)),color)
	for i in 125:
		var point := origin+Vector2(rng.randf_range(4,700),rng.randf_range(3,335))
		c.draw_circle(point,rng.randf_range(.45,1.15),Color(1.,.92,.8,rng.randf_range(.1,.55)))
	var moon := origin + Vector2((110.50-95.)*14,365.-14.24*14)
	var mars := origin + Vector2((130.10-95.)*14,365.-18.81*14)
	for i in range(12,0,-1):
		c.draw_circle(moon,16+i*3,Color(.9,.86,.72,.025))
		c.draw_circle(mars,2+i,Color(1.,.41,.2,.04))
	c.draw_circle(moon,17,Color("fcf3d9"),true,-1,true)
	# Limbe sombre à droite d'une lune décroissante.
	for i in range(-16,17):
		var r := sqrt(289.-i*i)
		c.draw_line(moon+Vector2(r*.813,i),moon+Vector2(r,i),Color("253443"),1.1)
	c.draw_circle(mars,2.8,Color("ffb486"))
	for i in 28:
		var h := rng.randf_range(22,87)
		var base := origin+Vector2(i*26,365.-h)
		c.draw_rect(Rect2(base,Vector2(minf(26.,706.-i*26),h+35)),Color("070f15"))
		if i%6==0:
			c.draw_rect(Rect2(base+Vector2(6,-14),Vector2(10,16)),Color("070f15"))
		if i%4==0:
			c.draw_rect(Rect2(base+Vector2(5,12),Vector2(3,5)),Color("ecb368"))
	ui._text(origin.x+18,origin.y+28,"14 AOÛT   /   23 H EDT      ·      VUE EST-SUD-EST",15,ui.DIM)
	ui._text(moon.x-80,moon.y+50,"Lune   110,5°  /  +14,2°",15,ui.LIGHT)
	ui._text(mars.x-50,mars.y+36,"Mars   130,1°  /  +18,8°",15,ui.AMBER)
	ui._text(origin.x+18,origin.y+385,"Azimut / hauteur calculés   ·   astres agrandis   ·   panorama fictif",15,ui.DIM)
