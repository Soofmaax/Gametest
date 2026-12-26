# Mission 01 — rapport de validation

**Archives PC de la PR #7 du 26 décembre 2026.** Les deux extractions ont été atteintes sous Linux et avec l’exécutable Windows sous Wine. Le jeu reste en revue. Les parties sont pilotées automatiquement. Aucune mesure de difficulté humaine n’a été effectuée.

Le [rapport Android du ticket #9](VALIDATION-ANDROID.md) couvre le portage tactile et les nouveaux essais de non-régression PC. Les empreintes ci-dessous restent celles des archives PC déjà distribuées.

## Protocole

1. Rejouer la suite sur `d895fc4`, tête initiale de la PR. Les huit trajets et la suite préexistante passent. Contrôler les relevés météorologiques avant de choisir l’ambiance.
2. Tester les modifications par domaine puis ensemble avec Godot 4.8 stable standard, simulation à 60 Hz. Comparer les temps aux mesures initiales. [Scripts de test](../tests/run.sh) et [instructions](../README.md).
3. Importer une archive Git propre de `e6ec288`, sans cache Godot ni anciens exécutables. Produire les deux ZIP avec [le script PC](../tools/export_pc.sh), les décompresser dans des dossiers neufs et exécuter `-- --verify`. Les changements ultérieurs concernent des tests hors export, l’encodage vidéo et la documentation.
4. Relancer la suite sur une nouvelle copie de `337c250` avec le test de compatibilité des sauvegardes. Contrôler les images et le son des deux MP4.

## Résultats des tests

| Domaine | Résultat observé |
|---|---|
| Mouvement | Course, saut, accroupissement, grille fermée, chariot, échelle, chute et préavis de lampe vérifiés. |
| Agents | 721 vérifications réussies sur la vue, les obstacles, la lumière, l’ouïe, les priorités, le contact, la recherche et la navigation. |
| Endurance | 108 000 pas, soit 30 minutes simulées, quatre patrouilles avec joueur caché. Marche, escalier, saut, porte et échelle traversés. Aucun arrêt supérieur à 3 secondes ou franchissement interdit détecté par la suite. |
| Météo | 16 parcours complets sans indice. Bruit de course détecté à 6,3 m sous les deux météos, à 6,8 m uniquement à sec et à 7,3 m dans aucun cas. Contrôle du taux visuel en patrouille puis en vigilance. |
| Interactions | Canette, checkpoint après la première patrouille, module, préavis des renforts et grille. Aucune ouverture avant la coupure de A. Trois secondes de montée avant passage. |
| Limites de temps | Au dernier pas de 1/60 s de A, avec capture imminente, la réponse gagne. Sur B, la réponse prime aussi sur la capture. Sans action, le même contact conduit à la capture. Passer devant la ligne ne suffit pas. |
| Captures | 20 captures consécutives dans la simulation puis 20 reprises automatiques dans la scène avec quatre Agents. Retour à l’état du module, sans ancien chrono, renforts masqués et aucun acteur supplémentaire. |
| Fermeture et reprise | Un processus joue par le bas jusqu’au module, écrit le point et se ferme. Un second reprend le module, la porte, les quatre indices, la météo, la radio et le préavis du renfort, puis gagne sur A. Fichiers d’essai indépendants de ceux du joueur. |
| Compatibilité | Test du schéma sans les trois champs ajoutés et de la restauration d’un indice sans conserver le suivant. Essai complémentaire avec un vrai fichier écrit par `d895fc4` au module à 85,77 s. Reprise avec pluie et zéro indice, extraction A à 133,35 s. |
| Entrées | Huit trajets par événements simulés, clavier puis manette, A et B par chaque voie aller-retour. Réaffectation persistante, navigation, gâchette et stick vérifiés séparément. |
| Pause | IA, chrono et voix suspendus. Reprise depuis le menu vérifiée. |
| Dossier | Les deux écrans de victoire ouvrent le dossier avec zéro ou quatre indices sur les états de test. Vérification des titres masqués, de la réécoute, des doublons, des réglages et de l’absence de bruit de détection. Les enregistrements montrent également les cas de trois et quatre découvertes en partie complète. |
| Rendu | Dix positions de la vue, transition de météo, objets du décor et contrôle d’images en 1280 × 720 sous OpenGL logiciel. L’examen visuel reste ponctuel. |
| Son | Douze répliques françaises. Test du mixage virtuel, de l’interruption des conversations, de la réécoute, des légendes et du recentrage. Énergies mesurées gauche/droite sur le contrôle de référence, environ 2,35/0,04 à gauche, 0,04/2,35 à droite et 0,76/0,76 sans spatialisation. |

## Temps des trajets sans capture

Secondes de simulation, arrondies au dixième. Les deux météos donnent les mêmes temps sur ces trajets que le prototype initial. [Le pilote](../game/pilot.gd) dispose d’un itinéraire connu et peut attendre à couvert. Sur A par les toits à l’aller et au retour, [le test](../tests/routes.gd) retire la liste des Agents et limite objets et obstacles à 3 m. Les autres essais peuvent exploiter des positions hors champ.

| Aller | Retour | Extraction A | Extraction B | Sonnerie à réponse sur A |
|---|---|---:|---:|---:|
| Toit | Toit | 69,2 | 287,8 | 17,1 |
| Toit | Quai | 98,3 | 287,8 | 46,2 |
| Quai | Toit | 105,6 | 324,3 | 17,1 |
| Quai | Quai | 133,4 | 324,3 | 44,8 |

Le délai de **65 s** est conservé. Rater A impose de dépasser la cour puis de franchir encore environ 143 m, avec un quatrième Agent, une ancienne cachette condamnée par la lumière et du métal sous l’arche. B prend plus de temps dans les quatre comparaisons. L’absence de compte à rebours sur B permet aussi d’attendre. L’effet sur la difficulté reste à mesurer.

## Enregistrements de parties

Les fichiers distribués sont des captures continues de Godot Movie Maker, 1280 × 720, 20 images/s, H.264 et AAC stéréo. [Le script](../tests/film.gd) envoie les commandes de jeu, sans téléportation ni neutralisation des patrouilles. Il lance la mission, s’immobilise volontairement pour provoquer une capture et ouvre le dossier à la fin. Les deux vidéos affichent « Pilotage automatique ». Aucun ajout de musique. Le pilote de B consulte les positions des patrouilles pendant ses attentes.

| Fichier | Durée et images | Repères depuis le début de la vidéo |
|---|---|---|
| `Blackout-A.mp4` | 1 min 43,20 s · 2 064 | Chariot et toit, module à 00:58, A sonne à 01:01, victoire à 01:18. Trois indices sur quatre. |
| `Blackout-B.mp4` | 5 min 58,30 s · 7 166 | Quai et porte, module à 01:35, A sonne à 01:37, coupure à 02:42, victoire sous l’arche à 05:33. Quatre indices sur quatre. |

Sur les deux vidéos, capture vers 00:21, motif affiché et reprise à 00:23. Le grésillement suit la prise du module. Les temps vidéo incluent le titre, la reprise et la visite du dossier. Les enregistrements ont précédé le correctif de fermeture et, pour B, la précision « municipal » dans la notice des rails. Aucun de ces changements ne modifie les trajets. Les deux MP4 ont été décodés entièrement avec FFmpeg sans erreur. ffprobe donne des pistes de même durée. Le niveau maximal est de −3,1 dB sur les deux captures. Contrôle visuel par échantillonnage, notamment les captures, le retour, le résultat et le dossier.

## Incidents et corrections

| Gravité | Observation | Décision et contre-essai |
|---|---|---|
| Majeure, régression de parcours | En retirant la pluie sans compensation, le trajet de référence débouchait sur une capture vers x = 127,7 m à 14,7 s. | Rayon des bruits à sec ×0,9 et hausse de détection visuelle hors vigilance ×0,9. Les 16 parcours aboutissent. Les règles de capture et le chrono restent inchangés. |
| Moyenne, lisibilité | À 218 m, le décalage vertical de toute la marche métallique séparait sa représentation du sol navigable. | Recalage des degrés et du caillebotis sur le profil de navigation. Repassage sur B. |
| Mineure, fermeture | À cadence accélérée, Godot signalait parfois six ressources Ogg encore utilisées, malgré une sortie réussie. Reproduit en mode détaillé avec les voix et l’ambiance. | Attendre la sortie de l’interface et le mixeur en temps réel. Deux cycles écriture/lecture à cadence fixe sans fuite, puis contrôle ajouté à la suite. |
| Environnement | Le dossier utilisateur Linux par défaut était interdit en écriture lors d’un essai. Les lignes aboutissaient mais le contrôle de sauvegarde échouait. | Dossiers XDG accessibles en écriture, contrôle complet réussi. Le jeu signale le défaut de sauvegarde si le disque reste indisponible. |

## Essais des archives

`unzip -t` et les empreintes SHA-256 sont valides. Les paquets contiennent les données intégrées, le guide et les licences. Le contrôle embarqué exécute quatre parcours avec pause et relecture des sauvegardes. Il affiche `BLACKOUT TEST OK` sur les deux cibles, sans écran puis avec affichage.

- **Linux x86-64** sur Debian 13, Mesa llvmpipe OpenGL 4.5. Le serveur graphique virtuel signale une synchronisation verticale indisponible.
- **Windows x86-64 sous Wine 10**. Le premier lancement graphique juste après le test sans écran n’a pas pu créer la fenêtre. Un lancement séparé du même exécutable avec affichage a réussi. Wine signale encore une fonction WinRT indisponible (`CreateDispatcherQueueController`, 0x80004001) et un avertissement de niveau de blanc SDR. Exécutable non signé.

Empreintes des fichiers remis avec le rapport, hors Git.

```text
d0ba08d3b38753ce7f396778cd37e3899cfa21696a0c4338ed081bf0ac27ec9b  Blackout-Windows-x64.zip
db63b5047b119161e6f46d6343fede3afd3c85930fbe896d09d396b6f899e393  Blackout-Linux-x64.zip
9b260606281e0ed8b44cde07be098d6893386a9fe6afd9bed1bc4922c62f8031  Blackout-A.mp4
6efbb67cc874afaa79b608d870f797ebc7c40f600df3bdffc7c9ef76e7666804  Blackout-B.mp4
```

## Validation encore attendue

Aucun Windows natif, manette physique, équipement audio réel ou GPU de joueur disponible. Les objectifs de 12–15 minutes en découverte et environ 7 minutes en rejouant restent à mesurer. La [grille de cinq séances](TEST-HUMAIN.md) est vierge. Les critères de quatre réussites autonomes avec compréhension des captures et de trois envies de rejouer restent ouverts. La [recherche](RECHERCHE.md) détaille les sources non consultables, dont les quatre vidéos d’époque et les témoignages du ticket #6. Aucun extrait de ces sources ne figure dans les vidéos de jeu.
