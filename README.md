# Gametest — Mission 01 : Blackout

Titre de travail du jeu, limité à la mission 01. **Prototype PC x86-64 et version de test Android, Godot 4.8 stable et GDScript.** Budget utilisé pour les outils et les ressources du jeu **0 €**.

## La nuit du 14 août 2003

La panne touche New York dans l’après-midi. À 23 h dans cette fiction, des voisins se prêtent un téléphone à fil sur Water Street. Une organisation profite de l’obscurité pour traquer les Runners. Retirer le module réactive ses capteurs sur batteries. L’heure de réalimentation du quartier reste inconnue.

Cette version de la [PR #7](https://github.com/Soofmaax/Gametest/pull/7) réunit les deux voies, les deux extractions et quatre découvertes facultatives. La [recherche documentaire](docs/RECHERCHE.md) distingue les données consultées, les reconstitutions et les références encore inaccessibles. Le projet reste limité à la mission 01.

## Premier essai de la 0.9.2

Pour une découverte sans aide, choisir **Nouvelle mission** et suivre l’Opérateur. L’initiation se joue dans la rue. Elle attend que chaque geste soit réalisé. Elle est active par défaut et peut se désactiver à l’accueil. **Reprendre** conserve une partie plus ancienne. Pour s’entraîner sans toucher à cette partie, ouvrir **Pause → Rejouer l’initiation**.

La pause affiche les commandes actuelles et permet de **rappeler l’objectif**, de passer l’exercice ou de désactiver les sous-titres et l’aide contextuelle. L’option **Repères de bruit et de direction** ajoute une distance et une flèche. Les indications de danger distinguent notamment le soupçon de la poursuite.

[État du ticket #16 et tests](docs/VALIDATION-INITIATION.md) · [Grille pour cinq premiers essais](docs/TEST-HUMAIN.md)

## Jouer sur Android

Ouvrir `Blackout-0.9.2.apk` sur un appareil ARM 64 ou 32 bits avec Android 7.0+ et OpenGL ES 3.0. Le portage du [ticket #9](https://github.com/Soofmaax/Gametest/issues/9) fonctionne en paysage. Utiliser les flèches à gauche et les actions à droite. Pour sauter en courant avec deux pouces, maintenir une direction et glisser de **Courir** vers **Saut**. La pause se trouve en haut à droite. Les graphismes allégés sont actifs par défaut. Les deux extractions, les découvertes et les points de reprise suivent les règles PC.

[Installation, captures et export APK](docs/ANDROID.md) · [Validation 0.9.2](docs/VALIDATION-INITIATION.md) · [Rapport antérieur 0.9.1](docs/VALIDATION-ANDROID.md)

## Jouer sur PC

Décompresser l’archive de sa plateforme et lancer `Blackout.exe` ou `./Blackout.x86_64`. Sous Linux, si nécessaire, rendre le fichier exécutable avec `chmod +x Blackout.x86_64`. Le jeu fonctionne hors ligne avec un pilote OpenGL 3.3 et un dossier utilisateur accessible en écriture pour les sauvegardes. Les paquets sont générés dans `builds/`, exclu du suivi Git. L’exécutable Windows est non signé.

Partir à gauche depuis Adams et atteindre Main. À l’aller, les auvents bordés de bleu permettent de disparaître dans un renfoncement. Observer la direction des torches, surveiller la jauge et se méfier des sols bruyants. Une canette se ramasse puis se lance dans la direction du regard. Les caisses se franchissent en sautant vers elles.

Au quai, pousser le chariot depuis sa droite, sauter dessus puis grimper à l’échelle. Le passage inondé et la porte offrent une seconde voie. Après avoir pris le module, repartir à droite. Les voies de l’aller et du retour sont indépendantes. Décrocher le combiné allumé. Si A est coupée, poursuivre jusqu’à B sous l’arche.

**Découvertes.** À proximité des voisins, des rails, de la radio ou de la façade d’emballages, utiliser la touche d’interaction. Continuer à avancer pendant les dialogues. Après A ou B, ouvrir **Ce qui s’est réellement passé** pour consulter les notices et réécouter les scènes sonores. Les deux fins restent accessibles sans aucune collecte. Les indices acquis après le dernier point de reprise sont à retrouver en cas de capture.

**Ambiance.** La nuit sèche s’appuie sur les relevés journaliers de Central Park. L’option **Pluie fictive** s’applique à la prochaine partie. Une reprise conserve la météo enregistrée, y compris la pluie des anciennes sauvegardes. Depuis le titre, **Le ciel de DUMBO** présente la position calculée de la Lune et de Mars.

| Action | Clavier | Manette |
|---|---|---|
| Marcher | Q ou A, D | Stick gauche horizontal |
| Grimper, descendre | Z ou W, S | Stick gauche vertical |
| Courir, s’accroupir | Maj, Ctrl | Gâchette droite, bouton droit |
| Sauter, grimper | Espace | Bouton bas |
| Interagir, se cacher ou ressortir | E | Bouton gauche |
| Pause | Échap | Start |

- Le guide de terrain et les options sont accessibles depuis le titre et la pause. Sur PC, les commandes de jeu se réaffectent dans **Options → Commandes**. F3 affiche les données de débogage.
- Les sous-titres, les indicateurs de bruit et de direction, le son, la spatialisation stéréo et la réduction des secousses et clignotements sont réglables.
- Sauvegarde à chaque étape de l’initiation, à couvert près de la patrouille ou au départ si on passe l’exercice, puis à Washington et lors de la prise du module. **Reprendre** restaure le dernier point. Relancer une nouvelle mission remplace cette sauvegarde. Fichiers `blackout-v1.save` et `controls.cfg` dans le dossier utilisateur de Godot, en général `%APPDATA%/Godot/app_userdata/Blackout` sous Windows ou `~/.local/share/godot/app_userdata/Blackout` sous Linux.

## Lancer depuis les sources

Installer [Godot 4.8 stable standard](https://github.com/godotengine/godot-builds/releases/tag/4.8-stable), importer `project.godot` et lancer avec F5. Les sons et polices sont fournis. En ligne de commande depuis la racine du dépôt, utiliser le binaire 4.8. Sur la machine de développement cloud, exécuter au préalable `export PATH="/workspace/.gametest-tools:$PATH"`.

```sh
godot --version
godot --headless --import
godot --path .
```

La simulation tourne à 60 Hz. `game/mission.gd` pilote les modes de jeu. `game/director.gd` orchestre la mission et délègue le mouvement, les interactions, la lumière, les bruits et les lignes. Les données de simulation sont séparées des nœuds de rendu afin de permettre les reprises et les tests sans écran. Voir `ai/tuning.gd`, `game/player.gd`, `game/phone.gd` et `game/water_street.gd` pour les réglages. Le décor et les personnages sont générés dans `view/`. Les menus, la radio et les commandes se trouvent dans `ui/`.

## Tester et exporter

Avec Bash et GNU timeout, `tests/run.sh` importe les ressources et exécute la suite. Sous Windows, chaque test peut être lancé séparément avec Godot. La suite croise les deux météos, les deux voies à l’aller et au retour et les lignes A et B. Elle relance Godot dans un second processus pour vérifier la sauvegarde. Sur le trajet A par les toits, un essai retire toutes les positions des Agents et les obstacles à plus de trois mètres des données transmises au pilote. Les temps des pilotes automatiques ne mesurent pas la difficulté humaine.

```sh
godot --headless --script res://tests/tutorial.gd
godot --headless --script res://tests/guidance.gd
godot --headless --fixed-fps 60 --script res://tests/intro_controls.gd
godot --headless --fixed-fps 30 --script res://tests/intro_film.gd -- --touch
godot --headless --script res://tests/routes.gd
godot --headless --fixed-fps 60 --script res://tests/touch.gd -- --touch
godot --headless --fixed-fps 60 --script res://tests/input_routes.gd
godot --headless -- --verify
```

Installer les modèles d’export officiels **4.8.stable** dans le gestionnaire de modèles de Godot. Les deux préréglages PC et le préréglage Android sont dans `export_presets.cfg`. Pour produire les archives avec les licences, utiliser `tools/export_pc.sh` sous Linux avec Bash, zip, unzip et sha256sum. Pour les binaires seuls, après import, utiliser les commandes suivantes.

```sh
mkdir -p builds/windows builds/linux
godot --headless --export-release "Windows Desktop" builds/windows/Blackout.exe
godot --headless --export-release Linux builds/linux/Blackout.x86_64
```

Pour vérifier le jeu exporté depuis son dossier, lancer `./Blackout.x86_64 --headless -- --verify` ou `.\Blackout.exe --headless -- --verify` sous Windows. Le contrôle utilise une sauvegarde temporaire dédiée et doit finir sur `BLACKOUT TEST OK` dans le journal de Godot. Le mode normal ouvre le menu principal.

## Filmer l’initiation et les extractions

Pour la démonstration du [ticket #16](https://github.com/Soofmaax/Gametest/issues/16), lancer `tools/record_intro.sh` après import. Godot enregistre le jeu et son mixage en continu à 30 images/s. Le pilote envoie des événements tactiles depuis l’accueil et sort du premier abri. La vidéo est destinée à la revue après le premier essai.

Après l’import, lancer `tools/record.sh A` puis `tools/record.sh B` sous Linux avec affichage X11, FFmpeg (libx264, AAC) et ffprobe. Prévoir environ 1,5 Go disponibles pour les deux AVI et leurs MP4 dans `builds/`. Le mode Movie Maker de Godot capture l’image et le mixage du jeu à 20 images/s. Le pilote attend une première capture avant de repartir du point de reprise. Sur B, il laisse volontairement la ligne A expirer. La sauvegarde des enregistrements est distincte de celle du joueur.

## Dossier de la mission

- [Bilan des essais et limites](docs/VALIDATION.md)
- [Grille de découverte pour cinq joueurs](docs/TEST-HUMAIN.md)
- [Sources historiques et questions ouvertes](docs/RECHERCHE.md)
- [Relevés météo et calcul du ciel](docs/METEO.md)
- [Mesures de Water Street et adaptation](docs/REPERES.md)
- [Sons, voix et polices](ui/SOURCES.md)
- [Licence du moteur](docs/GODOT-LICENSE.txt) et [composants tiers](docs/GODOT-COPYRIGHT.txt)

## Cahier des charges de la version en revue

La [fiche avant les tickets historiques](https://github.com/Soofmaax/Gametest/blob/d895fc4d38c73af0eb4d8fc581a0406cce42af54/README.md) reste consultable. La présente variante conserve la durée de la ligne A et propose une autre révélation ainsi qu’une météo sélectionnable.

## Vision du jeu

Jeu solo natif PC, puzzle-platformer d'infiltration et de fuite en 2,5D, décors 3D, un seul plan de déplacement avec chemins ramifiés et verticalité. Futur objectif PlayStation (portage distinct, accès et autorisations Sony nécessaires). Godot 4.8, GDScript ; budget zéro. Atmosphère oppressante, nuit chaude ou pluie facultative, néons désaturés, mouvement physique, interface discrète. Inspirations de genre : Inside et Matrix, sans copier leurs personnages, musique, décors ou éléments identifiants.

Chaque mission réinterprète un fait réel comme une fiction dans sa ville réelle, avec des objectifs variables, puis une extraction. Le joueur évite des poursuivants presque imbattables par l'observation, le décor, la fuite, la diversion. Un seul opérateur vocal fournit des informations parfois périmées, mais des indices permettent de détecter les erreurs. Les portes-portails, la possession de civils, les transports et mini-missions sont des mécaniques futures, hors prototype. L'échec d'une future mini-mission perd un indice ou un avantage facultatif sans bloquer la progression.

## Mission 01 — Blackout (variante en revue)

Inspirée de la panne électrique de New York en 2003 ; fiction située à DUMBO, Brooklyn, et non reconstitution historique. Nuit du 14 au 15 août, panne déjà en cours. Water Street suit la géographie réelle (Main, Washington, Adams, puis arche vers Anchorage Place). Intérieurs, entrepôt, cour, coffrets et grille sont fictifs. Avant le niveau gris définitif, mesurer les distances et angles d'après les données autorisées, consigner source/date/licence ; aucun détail non vérifié présenté comme historique.

La Ligne morte : boîtier de réparateur métallique, vieille ligne cuivre oubliée du système, combiné, voyant ambre et trois sonneries brèves. L'extraction réussit lorsque le joueur **répond**, pas simplement lorsqu'il atteint le boîtier. Les capteurs alimentés sur batteries permettent à l’organisation de repérer puis de couper A, déclenchant B. Le fonctionnement éventuel d’un appareil filaire dépend de la ligne.

Durée cible : 12–15 min première partie, environ 7 min rejouée. Valeurs initiales tunables.

### Aller Adams → Main
1. Z1 Adams : apprentissage mouvement, lampe de secours ; arche et grille fermée visibles ; pas de menace.
2. Z2 entre Adams et Washington : première patrouille, renfoncement, verre bruyant, canette à lancer.
3. Z3 Washington : traversée exposée en observant une torche. Cour A visible, Ligne éteinte.
4. Z4 vers Main : accès entrepôt. Voie haute rapide/exposée/sonore, chariot à pousser sous échelle ; voie basse sombre/lente avec porte grinçante. Les deux sont viables.
5. Z5 près de Main : récupérer le module, checkpoint, redémarrage des capteurs sur batterie, alerte.

### Retour Main → Washington → Adams
- R1 sortie entrepôt : A sonne et chronomètre commence.
- R2 toits bas ou passage couvert, descente obligatoire avant Washington. L'opérateur dit « passage libre », une ombre et des pas préviennent le contraire.
- R3 cour A : répondre avant expiration = réussite.
- R4 A manqué : coupe A, active B. Grille clignote, claque, s'ouvre en 3 secondes. 4e Agent annoncé ; repasser par Washington vers Adams, ancien renfoncement désormais éclairé.
- R5 arche : pièces métalliques bruyantes, atteindre et répondre à B (pas de chrono dans le prototype). La grille ne s'ouvre jamais avant l'activation B.
- Révélation finale sur A et B. L’organisation a profité de la panne pour traquer les Runners. Le dossier sépare les faits établis des éléments inventés.

Règles de conception : routes claires (pas un monde ouvert), hauteur utile et alternatives lisibles, longue ligne de vue rare, couvert et renfoncements, respirations temporaires, zones de pression puis décision, détails narratifs environnementaux, changement majeur annoncé par zone lors du retour, climax 20–40 s sans énigme nouvelle complexe. Caméra accompagne le changement de direction des vraies rues ; bâtiments côté caméra abaissés ou effacés pour garder la lisibilité.

### Règles initiales (configurations éditables)
- Joueur accroupi 1,5 m/s, marche 2,5, course 5. Agent patrouille 1,8, enquête 2,8, poursuite 5,6 ; 30 % plus lent sur échelles/obstacles.
- Vision cône 70°, portée 10 m, bloquée par obstacles solides. Jauge 0–100 : suspicion 40, poursuite 100. Lumière +125/s à <5 m, +60/s au-delà ; pénombre moitié ; ombre détectable à moins de 2 m ; accroupi ×0,6 ; hors vue décroissance 30/s.
- Bruits rayons : accroupi 1 m, marche 3, course 8, chute 6, métal 10, caisse 12. Pluie ×0,8, nuit sèche ×0,9, mur ×0,5. En ambiance sèche, une brume stylisée réduit aussi de 10 % l’accumulation de détection visuelle hors vigilance. Verre, caisses, surfaces métalliques, portes, chariot, lampes et canette ont de vraies conséquences. Une lampe annonce son allumage par 2 s de grésillement/clignotement (pas de punition aléatoire).
- IA : priorité désactivé → poursuite → recherche → enquête → suspicion → patrouille. Les Agents ne voient pas à travers les murs, n'ont pas connaissance omnisciente. Après 1 s de perte de vue, recherche de 3 points pendant 12 s, puis vigilance × durée 30 s. Plusieurs bruits : priorité puis plus récent. Si bloqué 3 s, recalcul sans téléportation visible. Liens de navigation manuels typés marche/saut/échelle/escalier/porte.
- Capture sans violence graphique : distance <0,8 m pendant 0,3 s. 2 Agents au calme, 3 à l'alerte, 4 après A manqué. Renfort annoncé 4 s avant, spawn >15 m et jamais toutes les routes bloquées.
- Chrono A initial 65 s, ajuster à environ 1,5× temps mesuré de la voie lente. B sans chrono, mais rater A exprès ne doit pas faciliter le parcours.
- Checkpoints départ, après Z2, prise du module. Capture remet état sauvegardé (incl. Agents, positions, bruits, objets, module, lumières, grille, téléphones, chrono, dialogues). Après module, reprise de la poursuite avec objectif acquis. Revenir au checkpoint depuis pause. Quitter et reprendre au dernier checkpoint. Pause fige IA, chrono, voix. Réponse au dernier instant valable ; si capture/expiration simultanées, réponse gagne. Chute ratée bruyante sans mort arbitraire, remontée possible.

### Contrôles et accessibilité
AZERTY/QWERTY : ZQSD/WASD, Maj course, Espace saut/grimpe, Ctrl accroupir, E interaction, Échap pause. Manette : stick gauche, gâchette droite course, bouton bas saut/grimpe, droit accroupir, gauche interagir, Start pause. Tout remappable. Caméra légère anticipation et dézoom de poursuite ; menace visible avant détection. Sous-titres (nom du locuteur), option indicateurs de bruit/flèche de destination, réduction secousses/clignotements. Par défaut interface minimale. Sons/voix provisoires originaux ou libres, provenance documentée.

## Plan d'exécution par Codex
Commencer par inspecter le dépôt et l'environnement. Réaliser les étapes progressivement, tester chaque modification et poursuivre de manière autonome tant que réversible. Ne pas s'arrêter à une scène vide.
1. Initialiser Godot/GDScript, commandes, tests, scène lançable, .gitignore.
2. Déplacements et caméra en salle d'essai.
3. Lumière, bruit, outils de debug.
4. Un Agent avec perception, patrouille et recherche.
5. Navigation verticale et poursuite.
6. Interactions et objets.
7. Checkpoints, réinitialisation complète.
8. Lignes A/B, escalade, cas simultanés.
9. Niveau complet gris fidèle à la référence publique et cohérent, routes aller-retour.
10. Voix provisoires, menus, accessibilité, tests et export Windows PC si possible.

Architecture : scènes/modules Player, Agent (cerveau/vue/ouïe), NoiseBus, LightZone, Interactable, Phone, Director, Checkpoint, Operator, Mission01 et configurations. Fonctions courtes, nommage clair, commentaires utiles. Aucun secret, dépendance payante, achat, publication externe ou périmètre console dans le prototype. Ressources libres uniquement, tenir un registre des sources/licences, pas de copie d'assets ou de musique protégés.

## Critères d'acceptation
- Parcours jouable début → module → A et début → module → B, clavier et manette. Toutes alternatives praticables.
- Grille fermée avant échec A. Chrono en pause figé, égalités résolues, sauvegarde et reprise exactes.
- Tests automatisés : capteurs, priorités IA, bruits, chronos, reset, navigation, 20 captures consécutives sans duplicata et sans ancien chrono, aucun Agent bloqué ou traversant un mur lors d'un test de 30 min.
- Vérifier que rater A volontairement ne facilite pas la mission.
- Objectifs de futurs tests humains (ne pas les déclarer réussis sans vrais testeurs) : 4/5 finissent sans aide et expliquent leur capture, 3/5 veulent rejouer l'autre route.
- Fournir README actualisé : installation, lancement, contrôles, test, export ; commits clairs, rapport des tests réels et limites, et exécutable Windows si vérifié. Le jeu reste un prototype à décors stylisés ; aucune mission 02, portails, possession, transports ou direction artistique finale à ce stade.

Ne pas prétendre avoir testé sur Windows, manette physique ou PlayStation sans test réel.
