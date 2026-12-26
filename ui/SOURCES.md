# Ressources de l’interface et de l’opérateur

- Police de titre [Anton](https://github.com/google/fonts/tree/main/ofl/anton), Copyright 2020 The Anton Project Authors. Police intégrée sans modification, SIL Open Font License 1.1, [texte complet](Anton-OFL.txt). Inclure cette licence avec toute redistribution du jeu.
- Corps de texte et panneaux 3D en [DejaVu Sans](https://dejavu-fonts.github.io/), version non modifiée de Debian, [licence Bitstream Vera](DejaVu-LICENSE.txt). Voir les [attributions du moteur](https://godotengine.org/license/).
- Sons et textes originaux du projet. Les bruitages, la pluie et les trois coups de sonnerie sont synthétisés dans [sound.py](source/sound.py) avec des bruits filtrés, des impulsions et des oscillateurs. Aucune musique ni banque d’échantillons externe.
- Vingt-quatre répliques françaises dans [lines.json](source/lines.json), synthèse vocale provisoire locale [eSpeak NG](https://github.com/espeak-ng/espeak-ng) (outil GPLv3+, voix `fr`, paquet `espeakng-loader==0.2.4`). Le traitement radio concerne l’opérateur et le bulletin. Les voisins ont un timbre et un débit propres, avec un léger écho de rue. Seuls les rendus audio Ogg Vorbis et les sous-titres sont nécessaires à l’exécution. Aucun moteur de synthèse n’est fourni dans le jeu.

## Ambiances et fiction

Les vingt et un messages de l’opérateur, la voisine, son voisin et le bulletin sont écrits pour le jeu. Aucun enregistrement d’époque ni aucune voix de témoin n’est repris. Le bulletin évoque les perturbations du métro et de la signalisation **à l’échelle de New York** décrites dans le [rapport du département des Transports des États-Unis](https://rosap.ntl.bts.gov/view/dot/4351/dot_4351_DS1.pdf). Il ne localise aucun incident à Water Street.

Les voisins et leurs accessoires sont inventés. Le dialogue suggère d’essayer un appareil filaire quand la base du sans-fil ne fonctionne plus. La disponibilité du service dépend de la ligne. Les Lignes A et B, les batteries des capteurs et la chasse aux Runners appartiennent à la fiction. La révélation décrit l’opération clandestine qui profite de la panne, sans lui en attribuer la cause.

- Sur l’aller, les murmures de rue viennent de répliques originales synthétisées et superposées. Le souffle de la radio à piles provient de bruit filtré. Les moteurs et trains habituels sont absents du mixage. Ces pistes ne déclenchent aucune détection.
- La nuit sèche utilise des froissements d’air et des stridulations synthétiques. La variante pluvieuse conserve son propre fond. Les deux ambiances diminuent pendant les dialogues.
- Au retour, le relais se ferme au retrait du module. Trois pas métalliques précipités se font entendre du côté de l’ombre, même si l’opérateur croit le passage libre. Les trois coups de téléphone portent loin pour guider l’extraction.
- Le mixage de [operator.gd](operator.gd) répartit les sons utiles selon leur position par rapport au joueur. Les pistes d’ambiance s’atténuent avec la distance. `pan_strength` va de 0 (centré) à 1 (stéréo). Les légendes directionnelles restent disponibles son coupé. Les répliques facultatives cèdent la place aux alertes de l’opérateur. La réécoute depuis le dossier ne modifie aucun état de mission.

## Production hors ligne

Les ressources sont déjà dans le dépôt. Pour changer les répliques, modifier `ui/source/lines.json`. Depuis la racine du dépôt sous Linux, avec FFmpeg et un environnement Python contenant NumPy, SciPy et espeakng-loader 0.2.4, lancer `python3 ui/source/sound.py`, puis `godot --headless --import`. La génération écrit les fichiers de `ui/audio` et le dictionnaire `ui/lines.gd`. Vérifier que les voix restent dans les créneaux de dialogue (4,15 secondes pour le module, 10 pour la révélation et 6 pour les autres). La génération échoue si une piste dépasse son créneau.

## Contrôle

`godot --headless --script res://ui/source/test.gd` vérifie la navigation dans les menus, la lecture et la suspension audio, le chargement des répliques, les entrées clavier et manette simulées et la persistance des échanges de touches. Aucun test matériel n’est déduit de ces simulations.

`godot --headless --script res://ui/source/test_audio.gd` mesure les deux canaux du mixage réel sur le pilote virtuel de Godot. Le test vérifie les directions gauche et droite, le centrage, les durées, l’échange des voisins, les interruptions, la pause, la réécoute du bulletin, les indices son coupé, la météo, la libération des bus audio et l’absence de modification de la simulation.
