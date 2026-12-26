extends RefCounted

# Les notices sont fixes. Seul l'ensemble des identifiants découverts est sauvegardé.
const NOTES := {
	"wire": {
		"x":197., "title":"Le combiné à fil", "action":"Écouter les voisins", "sound":"neighbor",
		"source":"Wired · Wireless Useless in Blackout", "date":"08 / 2003",
		"certainty":"Contexte technique",
		"text":"Une ligne de cuivre peut alimenter un téléphone simple depuis le central. Une base sans fil dépend souvent du secteur. Rien ne garantit le service. Les voisins et leurs appels sont inventés."
	},
	"track": {
		"x":132., "title":"Sous les pavés", "action":"Examiner les rails", "sound":"",
		"source":"NYC LPC · DUMBO Historic District · LP-2279", "date":"18 / 12 / 2007",
		"certainty":"Repère postérieur",
		"text":"Les rails évoquent le passé industriel du quartier. Le classement du secteur date de 2007. L’état des pavés et le tracé précis de ces rails en août 2003 restent inconnus."
	},
	"air": {
		"x":120., "title":"Une radio à piles", "action":"Écouter le bulletin", "sound":"bulletin",
		"source":"US DOT · Étude sur les transports à New York", "date":"14 / 08 / 2003",
		"certainty":"Échelle de la ville",
		"text":"À New York, la panne a immobilisé des rames et privé de nombreux carrefours de feux. Ce bulletin a été écrit pour le jeu. Il ne décrit aucun incident vérifié sur Water Street."
	},
	"box": {
		"x":54., "title":"La fabrique de boîtes", "action":"Observer la façade", "sound":"",
		"source":"NYC LPC · gpmc-yuvp · bâtiment 3000088", "date":"1904",
		"certainty":"Façade reconstituée",
		"text":"Au 112–128 Water Street, la ville répertorie une usine de la Robert Gair Company datée de 1904. Notre façade d’emballages est une évocation. Son lettrage est inventé."
	}
}

static func nearby(s: Dictionary) -> String:
	for id in NOTES:
		if absf(s.p.x-NOTES[id].x) < 1.5 and not s.found.has(id):
			return id
	return ""

static func discover(s: Dictionary, id: String):
	if s.found.has(id):
		return
	s.found.append(id)
	s.note_left = 3.
	if NOTES[id].sound:
		s.events.append(NOTES[id].sound)
