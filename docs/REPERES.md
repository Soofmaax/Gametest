# Water Street, mesures et adaptation

Relevé de développement le 26 décembre 2026 (horloge UTC de la machine). La source est le réseau **NYC Street Centerline** de NYC Open Data, diffusé sous forme de données spatiales par Kieran Healy dans [nycstreets, révision 009cfdda](https://github.com/kjhealy/nycstreets/tree/009cfddadbccce11827185e1b7fa8f37f160ada8). Le paquet est sous [licence MIT](nycstreets-LICENSE.md). Le jeu ne contient ni fond cartographique ni fichier géographique tiers. Les positions décrivent un réseau contemporain et n’attestent pas de l’état des lieux en 2003.

## Mesure

Dans `data/nyc_streets_sf.rda`, sélectionner les axes par `full_stree` et leurs extrémités communes dans Brooklyn. Les coordonnées sont projetées en NAD83 / New York Long Island (EPSG 2263, pieds US). Sur chaque segment, multiplier la distance euclidienne par 1200/3937 pour obtenir les mètres. Les orientations sont celles de la marche vers l'est, calculées par atan2(Δnord, Δest), en degrés depuis l'est de la grille, sens trigonométrique.

| De → vers | Longueur | Orientation |
|---|---:|---:|
| Main St → Washington St | 91,97 m | −2,91° |
| Washington St → Adams St | 70,08 m | −2,27° |
| Adams St jusqu'au coude vers l'arche | 20,52 m | −66,24° |
| Coude → Anchorage Pl, six segments de Water St | 63,56 m | +21,73 à +21,89° |

Le raccord après Washington passe donc par une section d'Adams St. Les inflexions principales sont de 64° vers la droite puis 88° vers la gauche. Environ 246 m au total.

Points utilisés, aux arrondis près, dans l’ordre du tableau.

```text
986836.5546 195489.6286
987137.9025 195474.2940
987367.6495 195465.1833
987394.7755 195403.5658
987432.5817 195418.6770
987461.0811 195430.0685
987492.6295 195442.7422
987523.4793 195455.0357
987542.0503 195462.4698
987588.3807 195481.0165
```

## Découpage de jeu

Le niveau déroule cette trajectoire sur un axe de 245 m. Le décor et le lacet amorti de la caméra suggèrent les inflexions sans inverser la commande gauche/droite. Main et Washington sont espacées de 93 m. Pour laisser une zone d’apprentissage hors de la première patrouille, le tronçon Washington–Adams a été étiré à 105 m et l’approche d’Anchorage comprimée à 41 m. L’arche est une évocation. Le quai inondé, l’entrepôt et son toit, les véhicules, la cour, les affiches, la grille, les téléphones et les événements de la mission sont fictifs.

## Repères visibles dans la mission

Le relevé ci-dessus totalise **246,13 m** entre les deux carrefours extrêmes. Dans la scène, le joueur se déplace entre les abscisses 0 et 245. Les panneaux de Main (3), Washington (96), Adams (201) et Anchorage Place (242) délimitent **239 m**. La différence de 6 m correspond aux marges jouables. Les distances du jeu se lisent sur cet axe, en mètres, sans conversion uniforme vers les distances de la ville.

À l’aller, on part d’Adams vers Main en passant devant la cour A. Le retour fait retraverser le quai jusqu’à Washington. Le trajet jusqu’à l’arche se joue seulement si la ligne A est coupée. Le tableau suit le trajet d’ouest en est pour faciliter la comparaison avec le relevé.

| Zone et abscisse de jeu | Élément représenté | Source et date | Certitude et limites | Licence ou usage |
|---|---|---|---|---|
| Tout le parcours | Axes des rues, échelle, deux changements de direction près d’Adams | [NYC Street Centerline via nycstreets][axes], mesure du 26 décembre 2026 | Mesures du réseau contemporain. La caméra pivote progressivement entre 194 et 222, avec une amplitude réduite pour maintenir le plan de jeu. | [MIT du paquet](nycstreets-LICENSE.md), mesures dérivées |
| Main, 3 à 75 | Module à 6, quai inondé et toit à 4 m de hauteur entre 20 et 75, porte à 33 | [Navigation](../ai/navigation.gd) et [niveau](../game/water_street.gd), prototype 2026 | Architecture de jeu inventée. L’eau sous le quai persiste même par temps sec. | Géométrie originale |
| Atelier, 54 | Façade à six baies et enseigne « PAPER BOXES » | [Inventaire NYC LPC gpmc-yuvp, copie figée][gair], entrée du 112–128 Water Street, 1904 | Adresse et année documentées dans l’inventaire. Position, volumes, couleurs et inscription inventés. Le lettrage historique reste à vérifier. | Métadonnées citées, aucun visuel repris |
| Water Street, 79–94 et 109–137, puis 214–242 | Pavés parmi les sections asphaltées. Rails affleurants de 80 à 93 et de 112 à 135 | [District industriel, registre national][district] du 22 septembre 2000 et [district municipal LP-2279][lpc] du 18 décembre 2007 | Les deux dates correspondent à des classements distincts. L’emplacement des rails, le calepinage et l’état des sols en août 2003 restent incertains. | Décor et matériau procéduraux originaux |
| Washington, 95–97 | Vue du treillis du Manhattan Bridge entre les façades, cour et ligne A à 97 | [Registre national, Manhattan Bridge, référence 83001694][pont], 30 août 1983 | Date d’inscription au registre. La silhouette, les appuis répétés et la perspective sont stylisés. La cour et le combiné sont fictifs. | Notice citée, modélisation originale |
| Entre Washington et Adams, 119–120 et 197 | Poste à piles sur un rebord, puis deux voisins assis autour d’une lampe, d’une radio et d’un téléphone filaire | [Radio et récits de la panne, WNYC][wnyc], rétrospective sur août 2003. [Notices du jeu](../game/archives.gd), 2026 | Scène originale d’entraide. Aucune adresse de témoin n’est attribuée aux personnages. | Personnages et accessoires originaux, aucun enregistrement d’archive |
| Atelier, 156 | Pendule à aiguilles arrêtée vers 4 h 11 | [Discussion MetaFilter][pendule], témoignages sur la panne de 2003, piste documentaire | Heure choisie pour la fiction. La pendule locale n’identifie ni l’heure exacte de la panne ni celle du jeu. La tour de la Williamsburgh Savings Bank reste hors scène. | Objet original, sans reprise de témoignage |
| Adams vers l’arche, 201–214 | Panneau de maintenance à 211 et grille motorisée à 214 | [Communiqué NYC DOT][dot], 2008, référence signalée dans le [ticket nº 1][ticket]. [Logique des lignes](../game/phone.gd), 2026 | Accès industriel fermé au public retenu comme hypothèse pour 2003. La grille, son numéro et son automatisme sont fictifs. | Panneau et mécanisme originaux |
| Arche, 214–242 | Arche centrée à 227, quatre stocks de poutrelles, palan à 229, métal bruyant à 218 et 231, ligne B à 240 | [NYC DOT][dot], 2008, référence indirecte. [Décor industriel](../view/industry.gd), 2026 | L’usage de découpe et de stockage du métal est rapporté par le ticket. Le plan de l’atelier, le matériel et le téléphone sont imaginés. Aucun aménagement public sous l’arche. | Modélisation originale, sans image d’archive |
| Plusieurs façades | Six coffrets à voyants ambre et quatre ventilateurs qui redémarrent après la prise du module | [Décor industriel](../view/industry.gd), 2026 | Redémarrage local fictif. Ces accessoires de fond n’interviennent pas dans la détection. | Création originale |

### Points de contrôle

- **Gair.** Dans la copie de l’inventaire, deux fiches partagent l’identifiant `3000088`. La fiche « Robert Gair Company » associe le 41–49 Washington Street, également désigné 112–128 Water Street, à 1904 et au béton armé. Celle du 51–59 Washington Street, également désigné 97–119 Front Street, indique 1908. La façade du jeu ne reproduit aucun de ces deux édifices à l’identique.
- **Pont.** L’année 1983 date le classement du Manhattan Bridge. Elle ne renseigne ni sur sa construction ni sur l’état de l’arche en 2003. Le relevé mesure le chemin jusqu’à Anchorage Place. Aucun relevé dimensionnel de la voûte n’a été utilisé.
- **Accès.** La [grille du jeu](../view/street.gd) reste fermée à l’aller, après la prise du module et pendant les 65 secondes de la ligne A. À l’expiration de A, la ligne B s’active et la grille monte pendant trois secondes. [Joueur](../game/player.gd) et [Agents](../ai/navigation.gd) restent bloqués jusqu’à la fin de l’ouverture. Décrocher sur A termine la mission avec la grille fermée.
- **Sources et droits.** Le réseau de travail a refusé l’accès direct au communiqué NYC DOT et au PDF municipal LP-2279 (HTTP 403). La date du classement municipal provient des métadonnées du district. Les usages de l’arche et l’état des sols demandent encore une vérification sur pièces. Les liens documentaires ne confèrent aucun droit de reproduction sur les textes, photographies ou plans. Les [fonds de la NYU][nyu], ceux du [Smithsonian][aaa] et les [orthophotographies de la ville][ortho] restent des pistes à vérifier, y compris pour leurs conditions d’utilisation. Pour l’éclairage et la météo, voir [le relevé météorologique](METEO.md).

[axes]: https://github.com/kjhealy/nycstreets/tree/009cfddadbccce11827185e1b7fa8f37f160ada8
[gair]: https://github.com/joshgreenman1973/nyc-landmark-architects/blob/d52d428d4f36ea0daa503c1f57f1509e6abdf54a/data.js
[district]: https://npgallery.nps.gov/AssetDetail/NRIS/00001151
[lpc]: https://s-media.nyc.gov/agencies/lpc/lp/2279.pdf
[pont]: https://historicplacesatlas.com/places/manhattan-bridge-83001694
[wnyc]: https://wnyc.org/story/312352-remembering-2003-blackout/
[pendule]: https://www.metafilter.com/27673/Welcome-to-the-Blackout-History-Project
[dot]: https://www.nyc.gov/html/dot/html/pr2008/pr08_035.shtml
[ticket]: https://github.com/Soofmaax/Gametest/issues/1
[nyu]: https://findingaids.library.nyu.edu/cbh/cbhm_0017/contents/aspace_e69948fe5237535dde9336d1ee5d328b/
[aaa]: https://www.aaa.si.edu/collections/dumbo-arts-center-records-16262/series-7
[ortho]: https://gis.nyc.gov/tiles/
