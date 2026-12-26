# Blackout · Essai de la mission 01 en version 0.9.2

[Ticket #16](https://github.com/Soofmaax/Gametest/issues/16) · [PR #7](https://github.com/Soofmaax/Gametest/pull/7) · [Installation](ANDROID.md) · [Grille de découverte](TEST-HUMAIN.md)

**À valider par des joueurs.** Le premier retour sur la 0.9.0 signale une mission non terminée, sans localisation du blocage. La mise à jour Android a été acceptée sur émulateur. Le jeu a pu être parcouru avec les scripts compilés de l’APK sous Godot Linux. Le rendu sur téléphone, les performances et la compréhension par les novices restent à mesurer.

## Découverte sans aide

Pour un premier essai, proposer uniquement de commencer une nouvelle mission. Garder la vidéo et la description détaillée des gestes pour le débriefing. Une ancienne partie peut être reprise. Depuis la pause, **Rejouer l’initiation** permet de s’entraîner sans remplacer le point de reprise.

| Critère | Observation disponible | Reste à vérifier |
|---|---|---|
| Jouer et comprendre le module | Les dix étapes, l’approche du module puis la prise passent en simulation | Première réalisation sans explication et récit du but par un novice |
| Extraire sur A et B | Les deux lignes ont été décrochées, avec et sans initiation. B est testée après expiration volontaire de A | Compréhension de la coupure et du nouveau trajet |
| Quatre novices sur cinq | Aucun résultat humain sur cette bêta | Cinq séances et explication des captures. Rapporter séparément les joueurs sans capture |
| Mise à jour, commandes et vidéo | Paquet signé, reprise interversion, installation virtuelle, capture Godot | Reprise et ergonomie sur le BV9600 Pro et le téléphone du second testeur |

## Ce qui a changé

- Les six premières étapes sur Adams attendent les gestes du joueur, sans chronomètre ni Agent. Deux vraies caisses, une poutre, le métal éclairé et le premier renfoncement permettent d’apprendre à marcher, sauter, s’accroupir, courir et agir. Chaque étape est enregistrée.
- La première torche apparaît une fois le joueur caché. Observer, ressortir, ramasser, détourner la patrouille puis se remettre à couvert sont sans risque de capture pendant la démonstration. La canette déclenche l’ouïe de l’Agent. La mission reprend dans l’abri à la fin de l’enquête guidée. Le départ classique reste disponible.
- La pause illustre les commandes actives et propose un rappel. L’exercice peut être désactivé à l’accueil, passé en cours de jeu ou rejoué depuis une partie en pause. L’aide automatique intervient après environ 11 s sans progrès, précise le conseil à 26 s et le répète ensuite à 24 s d’intervalle si la situation le permet. Le danger et la radio ont priorité. La flèche de distance reste facultative.
- Le seuil de mise en route et les 65 s de A sont inchangés. L’Opérateur prévient avant la prise. La ligne B est indiquée après la coupure. La capture expose pendant 3,5 s le stimulus mémorisé par l’Agent et le contact. Un bruit seul ne suffit pas à capturer le joueur.
- Le premier indice facultatif, les voisins sur Adams, se trouve derrière le joueur à la fin de l’exercice. Il peut revenir sur ses pas. Le départ classique permet de l’obtenir directement. Aucun indice n’est exigé pour l’extraction.

## Vérifications automatiques

La suite de référence sur `7856f4b` a été exécutée avant les modifications. La suite étendue a été relancée à partir d’une archive Git propre avec Godot 4.8 stable. La physique est à 60 Hz. Les pilotes automatiques servent à reproduire les entrées. Leurs temps de parcours ne mesurent pas la difficulté pour un joueur.

| Contrôle | Résultat |
|---|---|
| [Mouvement](../tests/movement.gd) et [initiation](../tests/tutorial.gd) | Les huit caisses et le chariot, à ses deux positions, se franchissent sans course, dans les deux sens. Aucun saut avec élan imposé. Quatre initiations, temps sec ou pluie, avec ou sans détours. Arrêts de 75 s, essai de lancer du mauvais côté et retour aux objets dépassés. Huit extractions après le nouveau point à couvert, A et B par toit ou quai dans les deux météos. |
| [Conseils et sauvegarde](../tests/guidance.gd) | Conseils gradués et répétés, désactivation, rappel, soupçon, poursuite, dix répliques, dix points relus sur disque, passage et répétition. À 1,25 s de la coupure, terminer ou interrompre la répétition restitue la partie, le chrono, la poursuite et le point de reprise. |
| [Entrées réaffectées](../tests/intro_controls.gd) | Dix étapes terminées par événements clavier et manette simulés à 30 et 60 images/s, libellés correspondants et pause. Profil tactile séparé. |
| [Rendu](../view/check_lesson.gd) | Dix étapes et sept types de proximité testés dans les deux qualités. Captures paysagères sur fenêtre de 800 × 360, 1280 × 720 et 2248 × 1080 sous Linux. Les bandes hors du cadre 16:9 sont exclues des images sauvegardées. |
| Régressions | 721 contrôles d’IA, 16 combinaisons météo et voies aller-retour sur A et B, huit parcours clavier ou manette, 20 captures et reprises, téléphone à la limite du délai, audio, dossier, fermeture et réouverture. |
| [Contenu extrait de l’APK](../tests/packaged_android.py) | À chacune des cadences imposées de 30 et 60 images/s, deux parcours tactiles depuis l’initiation jusqu’à A par le toit et B par le quai, plus quatre parcours avec initiation désactivée. Douze extractions au total. Glissement Courir vers Saut, trois doigts, pause, perte de focus, retour Android simulé, reprise au module et qualité. |

Deux défauts de test ont été corrigés. Un instantané de la dixième étape pouvait être remplacé par celui de la canette en vol. Le contrôle distingue maintenant les deux. Sous charge, la fermeture d’une scène de test pouvait précéder la libération de ses lecteurs audio. Les essais concernés attendent la sortie de l’arbre. La suite détecte aussi les assertions écrites par Godot quand il rend un statut nul.

## APK et migration

Export de `e9e915a` depuis une archive propre. Les modifications suivantes concernent les tests et la documentation.

| Vérification | Mesure |
|---|---|
| Fichier | `Blackout-0.9.2.apk` · 53 212 942 octets |
| SHA-256 | `d30e90967d63becdc502da24a800164c2c7fb45f5ea724b651502ccfa17a5858` |
| Paquet | `com.soofmaax.blackout` · 0.9.2 · versionCode 11 · ARM64 et ARMv7 |
| Manifeste | API minimale 24, cible 36, OpenGL ES 3.0, paysage, zéro permission, débogage désactivé |
| Certificat SHA-256 | `aebbf7dab626ca69d214385a505e81ef65e77de94d84129ae4ac690a13edf020` |
| Contrôles | ZIP, alignement, signatures v2 et v3, ressources et licences, clé privée absente, même certificat et même identifiant que les versions 0.9.0 et 0.9.1 |

**Reprise directe 0.9.0 → 0.9.2 sous Godot Linux.** Un processus avec le contenu extrait de la 0.9.0 sauvegarde au module puis se ferme. Un second processus chargé depuis la 0.9.2 retrouve le module, les quatre indices, la porte ouverte, la météo, la radio, le délai de renfort et le chrono à zéro puis termine sur A. Les pilotes de test sont chargés séparément. La logique jouée provient des APK.

**Installation Android 7.0 ARMv7 sur émulateur.** Sur le même appareil virtuel déjà passé de la 0.9.0 à la 0.9.1, `pm install -r` a renvoyé `Success` pour la 0.9.2. Les codes 9, 10 et 11 ont conservé l’identifiant utilisateur Android et la date de première installation. Au lancement par l’activité publique, le pilote virtuel échoue dans `eglCreateContext` avec `EGL_BAD_CONFIG` avant l’accueil, comme lors du [test antérieur](VALIDATION-ANDROID.md). La reprise d’une partie jouée sur Android et le fonctionnement ARM64 restent à confirmer sur matériel compatible.

**PC.** Linux x86-64 et Windows x86-64 ont été réexportés séparément. Les deux ZIP passent le contrôle d’intégrité et les deux exécutables terminent les quatre parcours de `--verify` avec `BLACKOUT TEST OK`, sous Linux et sous Wine 10 en mode sans affichage. Les fichiers PC antérieurs ont gardé leurs empreintes. Windows natif et la manette physique n’ont pas été testés.

## Démonstration à consulter après l’essai

[Vidéo de l’initiation](android/Blackout-Initiation.mp4) · [Pilote](../tests/intro_film.gd) · [Script de capture](../tools/record_intro.sh)

Capture continue du jeu par Godot Movie Maker sur Linux, en profil tactile. Les commandes sont des événements tactiles simulés, du choix de la nouvelle mission à la sortie du premier abri. La piste sonore provient du mixeur du jeu. Contrôle du MP4 par décodage, lecture d’images réparties sur le parcours et mesure de la piste audio.

- 1 420 images à 30 images/s, 1280 × 720, durée 47,33 s, H.264 et AAC stéréo.
- 8 624 730 octets. SHA-256 `afab36c4964cde55829caa2c27a54edb7e1c5bfd6fd8603ca32884aa1e1d89e7`.

## Reproduire les essais

Avec le moteur et les outils indiqués dans le [guide Android](ANDROID.md), après avoir placé les APK de référence dans `builds/android` et importé les ressources du projet, exécuter les commandes suivantes. Le dernier script demande un affichage OpenGL et FFmpeg.

```bash
tests/run.sh
python3 tests/packaged_android.py --previous builds/android/Blackout-0.9.0.apk
python3 tests/android_upgrade.py builds/android/Blackout-0.9.1.apk builds/android/Blackout-0.9.2.apk
tools/record_intro.sh
```
