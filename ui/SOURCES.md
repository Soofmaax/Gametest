# Ressources de l’interface et de l’opérateur

- Police de titre [Anton](https://github.com/google/fonts/tree/main/ofl/anton), Copyright 2020 The Anton Project Authors. Police intégrée sans modification, SIL Open Font License 1.1, [texte complet](Anton-OFL.txt). Inclure cette licence avec toute redistribution du jeu.
- Corps de texte et panneaux 3D en [DejaVu Sans](https://dejavu-fonts.github.io/), version non modifiée de Debian, [licence Bitstream Vera](DejaVu-LICENSE.txt). Voir les [attributions du moteur](https://godotengine.org/license/).
- Sons et textes originaux du projet. Les bruitages, la pluie et les trois coups de sonnerie sont synthétisés dans [sound.py](source/sound.py) avec des bruits filtrés, des impulsions et des oscillateurs. Aucune musique ni banque d’échantillons externe.
- Neuf répliques françaises dans [lines.json](source/lines.json), synthèse vocale provisoire locale [eSpeak NG](https://github.com/espeak-ng/espeak-ng) (outil GPLv3+, voix `fr`, paquet `espeakng-loader==0.2.4`). Les répliques sont filtrées pour simuler une liaison radio. Seuls les rendus audio Ogg Vorbis et les sous-titres sont nécessaires à l’exécution. Aucun moteur de synthèse n’est fourni dans le jeu.

## Production hors ligne

Les ressources sont déjà dans le dépôt. Pour changer les répliques, modifier `ui/source/lines.json`. Depuis la racine du dépôt sous Linux, avec FFmpeg et un environnement Python contenant NumPy, SciPy et espeakng-loader 0.2.4, lancer `python3 ui/source/sound.py`, puis `godot --headless --import`. La génération écrit les fichiers de `ui/audio` et le dictionnaire `ui/lines.gd`. Vérifier que les voix restent dans les créneaux de dialogue (6 secondes par réplique, 10 pour la dernière).

## Contrôle

`godot --headless --script res://ui/source/test.gd` vérifie la navigation dans les menus, la lecture et la suspension audio, le chargement des répliques, les entrées clavier et manette simulées et la persistance des échanges de touches. Aucun test matériel n’est déduit de ces simulations.
