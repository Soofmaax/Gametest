# Mission 01 — rapport de validation

Les essais portent sur le code de jeu du commit `ae647e6`, Godot 4.8 stable standard, simulation à 60 Hz. Les modèles d’export officiels 4.8 ont été vérifiés avec la somme SHA-512 de la publication. Le prototype fonctionne localement et sans réseau.

## Résultats automatisés

La suite `tests/run.sh` s’est terminée avec le code 0. Le contrôle `--verify` a également réussi depuis une archive Git décompressée dans un dossier neuf après import.

| Domaine | Résultat observé |
|---|---|
| Déplacement | Course, saut sur obstacle, accroupissement, grille fermée, échelle dépendante du chariot, chute et préavis de lampe vérifiés. |
| Agents | 721 vérifications réussies sur la vue, les obstacles, la lumière, l’ouïe, les priorités, le contact, la recherche et la navigation. |
| Endurance | 108 000 pas, soit 30 minutes simulées, quatre patrouilles avec joueur caché. Marche, escalier, saut, porte et échelle traversés. Aucun arrêt supérieur à 3 secondes ni franchissement interdit détecté par les contrôles de la suite. |
| Interactions et état | Lancer de canette, checkpoint après Z2, prise du module, reprise disque, préavis des renforts, ouverture en 3 secondes, absence de victoire au simple passage, priorité du décrochage aux deux téléphones. |
| Captures | 20 captures consécutives dans la simulation puis 20 reprises automatiques dans la scène avec les quatre Agents en jeu. Retour à l’état du module, sans ancien chrono, avec les deux renforts masqués et aucun acteur supplémentaire. |
| Entrées | Huit trajets complets par événements Godot simulés, clavier puis manette, A et B par chaque voie aller-retour. Réaffectation persistante, navigation, gâchette et stick vérifiés séparément. |
| Présentation | Dix positions de la vue contrôlées. Captures examinées en 1280 × 720 sous OpenGL logiciel. Neuf voix chargées, lecture et suspension par le moteur audio testées avec sortie factice. |
| Pause | État du monde inchangé pendant la pause, y compris IA et minuterie A. Reprise depuis le menu vérifiée. |

## Temps des trajets

Temps de simulation en secondes, arrondis au dixième, pour les huit parcours de `tests/routes.gd`. Le pilote ne téléporte pas le joueur et laisse les Agents actifs. Il connaît les positions exactes des patrouilles, court dès que possible et attend à couvert, notamment pour provoquer la coupure de A.

| Aller | Retour | Extraction A | Extraction B | De la sonnerie à la réponse sur A |
|---|---|---:|---:|---:|
| Toit | Toit | 69,2 | 287,8 | 17,1 |
| Toit | Quai | 98,3 | 287,8 | 46,2 |
| Quai | Toit | 105,6 | 324,3 | 17,1 |
| Quai | Quai | 133,4 | 324,3 | 44,8 |

Le délai initial de 65 s a été conservé, soit environ 1,45 fois le retour quai après un aller quai. Rater A impose de dépasser la cour puis de franchir encore environ 143 m, avec un quatrième Agent, une ancienne cachette condamnée par la lumière et du métal sous l’arche. B a pris davantage de temps dans les quatre comparaisons. La difficulté ressentie, notamment le bénéfice éventuel d’une attente sans pression temporelle sur B, demande des essais humains.

## Exécutables

Les deux archives ont passé `unzip -t` et le contrôle SHA-256. Les paquets sont autonomes, avec données intégrées et licences jointes. Le contrôle embarqué `-- --verify` exécute quatre parcours avec rendu aux changements de phase, vérification de la pause et relecture des sauvegardes. Il retourne 0 et affiche `BLACKOUT TEST OK` sur les deux cibles.

- **Linux x86-64** sur Debian 13, Mesa llvmpipe OpenGL 4.5. Le serveur graphique virtuel signale une synchronisation verticale indisponible.
- **Windows x86-64** sous Wine 10, sans écran puis avec OpenGL logiciel. Les deux essais aboutissent. Avec affichage, Wine signale une fonction WinRT indisponible (`CreateDispatcherQueueController`, 0x80004001) et un avertissement de niveau de blanc SDR. Aucun échec des parcours. La police du corps et des panneaux est embarquée pour fonctionner même sans police système.
- Aucun test sous Windows natif, avec une manette physique, sur PlayStation ou avec une sortie sonore matérielle. Aucune mesure sur un GPU de joueur. Les durées visées de 12–15 minutes à la découverte et 7 minutes en rejouant restent à mesurer auprès de joueurs.

## Prochaine séance de jeu

Faire jouer cinq personnes sans consigne de parcours. Relever voie choisie, temps total avec reprises, nombre de captures, explication donnée après la première capture, ligne atteinte et envie de rejouer par l’autre voie. Les seuils de quatre réussites autonomes avec compréhension des captures et de trois souhaits de rejouer sont à évaluer.
