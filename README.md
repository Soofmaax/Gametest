# Gametest — Mission 01 : Blackout

Dépôt privé du jeu, titre final à définir. **État initial : cahier des charges, pas encore de jeu compilé.**

## Vision du jeu

Jeu solo natif PC, puzzle-platformer d'infiltration et de fuite en 2,5D, décors 3D, un seul plan de déplacement avec chemins ramifiés et verticalité. Futur objectif PlayStation (portage distinct, accès et autorisations Sony nécessaires). Godot 4.8, GDScript ; budget zéro. Atmosphère oppressante, pluie, néons désaturés, mouvement physique, interface discrète. Inspirations de genre : Inside et Matrix, sans copier leurs personnages, musique, décors ou éléments identifiants.

Chaque mission réinterprète un fait réel comme une fiction dans sa ville réelle, avec des objectifs variables, puis une extraction. Le joueur évite des poursuivants presque imbattables par l'observation, le décor, la fuite, la diversion. Un seul opérateur vocal fournit des informations parfois périmées, mais des indices permettent de détecter les erreurs. Les portes-portails, la possession de civils, les transports et mini-missions sont des mécaniques futures, hors prototype. L'échec d'une future mini-mission perd un indice ou un avantage facultatif sans bloquer la progression.

## Mission 01 — Blackout (fiche validée v1)

Inspirée de la panne électrique de New York en 2003 ; fiction située à DUMBO, Brooklyn, et non reconstitution historique. Environnement de nuit sous la pluie, panne déjà en cours. Water Street suit la géographie réelle (Main, Washington, Adams, puis arche vers Anchorage Place). Intérieurs, entrepôt, cour, coffrets et grille sont fictifs. Avant le niveau gris définitif, mesurer les distances et angles d'après les données autorisées, consigner source/date/licence ; aucun détail non vérifié présenté comme historique.

La Ligne morte : boîtier de réparateur métallique, vieille ligne cuivre oubliée du système, combiné, voyant ambre et trois sonneries brèves. L'extraction réussit lorsque le joueur **répond**, pas simplement lorsqu'il atteint le boîtier. Quand le courant revient, le système retrouve ses yeux et coupe A, déclenchant B.

Durée cible : 12–15 min première partie, environ 7 min rejouée. Valeurs initiales tunables.

### Aller Adams → Main
1. Z1 Adams : apprentissage mouvement, lampe de secours ; arche et grille fermée visibles ; pas de menace.
2. Z2 entre Adams et Washington : première patrouille, renfoncement, verre bruyant, canette à lancer.
3. Z3 Washington : traversée exposée en observant une torche. Cour A visible, Ligne éteinte.
4. Z4 vers Main : accès entrepôt. Voie haute rapide/exposée/sonore, chariot à pousser sous échelle ; voie basse sombre/lente avec porte grinçante. Les deux sont viables.
5. Z5 près de Main : récupérer le module, checkpoint, redémarrage partiel du courant, alerte.

### Retour Main → Washington → Adams
- R1 sortie entrepôt : A sonne et chronomètre commence.
- R2 toits bas ou passage couvert, descente obligatoire avant Washington. L'opérateur dit « passage libre », une ombre et des pas préviennent le contraire.
- R3 cour A : répondre avant expiration = réussite.
- R4 A manqué : coupe A, active B. Grille clignote, claque, s'ouvre en 3 secondes. 4e Agent annoncé ; repasser par Washington vers Adams, ancien renfoncement désormais éclairé.
- R5 arche : pièces métalliques bruyantes, atteindre et répondre à B (pas de chrono dans le prototype). La grille ne s'ouvre jamais avant l'activation B.
- Fin : la panne était volontaire, destinée à repérer les Runners par leurs déplacements dans le noir.

Règles de conception : routes claires (pas un monde ouvert), hauteur utile et alternatives lisibles, longue ligne de vue rare, couvert et renfoncements, respirations temporaires, zones de pression puis décision, détails narratifs environnementaux, changement majeur annoncé par zone lors du retour, climax 20–40 s sans énigme nouvelle complexe. Caméra accompagne le changement de direction des vraies rues ; bâtiments côté caméra abaissés ou effacés pour garder la lisibilité.

### Règles initiales (configurations éditables)
- Joueur accroupi 1,5 m/s, marche 2,5, course 5. Agent patrouille 1,8, enquête 2,8, poursuite 5,6 ; 30 % plus lent sur échelles/obstacles.
- Vision cône 70°, portée 10 m, bloquée par obstacles solides. Jauge 0–100 : suspicion 40, poursuite 100. Lumière +125/s à <5 m, +60/s au-delà ; pénombre moitié ; ombre détectable à moins de 2 m ; accroupi ×0,6 ; hors vue décroissance 30/s.
- Bruits rayons : accroupi 1 m, marche 3, course 8, chute 6, métal 10, caisse 12. Pluie ×0,8 ; mur ×0,5. Verre, caisses, surfaces métalliques, portes, chariot, lampes et canette ont de vraies conséquences. Une lampe annonce son allumage par 2 s de grésillement/clignotement (pas de punition aléatoire).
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
- Fournir README actualisé : installation, lancement, contrôles, test, export ; commits clairs, rapport des tests réels et limites, et exécutable Windows si vérifié. Le jeu reste un prototype gris ; aucune mission 02, portails, possession, transports ou direction artistique finale à ce stade.

Ne pas prétendre avoir testé sur Windows, manette physique ou PlayStation sans test réel.
