# Blackout · Validation de la bêta Android 0.9.1

Mission 01, [ticket #9](https://github.com/Soofmaax/Gametest/issues/9), [PR #7](https://github.com/Soofmaax/Gametest/pull/7). Les deux extractions ont été atteintes uniquement par commandes tactiles simulées. Les mesures sur les téléphones des testeurs restent à faire. [Installation et mise à jour](ANDROID.md) · [Notice à transmettre](BETA-ANDROID.txt).

## Contrôle de l’APK

L’export a été effectué depuis une copie Git propre de `da62616` avec Godot 4.8 stable standard, son modèle Android de production, le JDK Temurin 17 et les outils gratuits du SDK Android. Les modifications suivantes portent sur les essais et la documentation. Dépense totale pour le portage **0 €**.

| Vérification | Résultat |
|---|---|
| Fichier | `Blackout-0.9.1.apk` · 52 939 353 octets |
| SHA-256 du fichier | `87f3e429764fea92defddc3c706d33e08437cd1b2f6807fc183c178b26bde87a` |
| Application | `com.soofmaax.blackout` · 0.9.1 · versionCode 10 |
| Manifeste | Minimum API 24 (Android 7.0), cible API 36, OpenGL ES 3.0, orientation `userLandscape`, lanceur présent |
| Confidentialité | Zéro permission demandée, y compris réseau. Débogage désactivé et sauvegarde Android externe désactivée. Le jeu écrit dans son stockage privé. |
| Bibliothèques contrôlées avec `readelf` | `libgodot_android.so` et `libc++_shared.so` dans chaque ABI. ARM64 AArch64, ELF64, segments alignés sur 16 Kio. ARMv7 EABI5, ELF32, alignement 4 Kio. |
| Paquet | `unzip -t` et `zipalign -c -P 16 4` réussis. Scène, projet compilé, commandes, audio et licences présents. Aucun test, fichier de signature privé ou export PC embarqué. |
| Signature | `apksigner verify` réussit en v2 et v3. Un certificat de développement RSA 3072 bits, clé locale hors dépôt. |
| SHA-256 du certificat | `aebbf7dab626ca69d214385a505e81ef65e77de94d84129ae4ac690a13edf020` |

La version minimale du manifeste constitue un critère d’installation. Le pilote graphique, la mémoire et le fonctionnement du tactile restent à vérifier par modèle. Aucune publication Google Play, invitation au dépôt ou diffusion sur un service tiers.

## Essais automatisés de bout en bout

[Le test du paquet](../tests/packaged_android.py) vérifie la signature et extrait les ressources de l’APK. Il lance ces scripts compilés avec Godot Linux 4.8 sans affichage. [Le pilote de test](../tests/touch.gd) injecte des pressions, déplacements et relâchements de doigts par `Input.parse_input_event`. Il passe par les menus et le système d’actions du jeu. Il connaît les patrouilles et les objets. La simulation physique est conservée et le rendu est espacé pour accélérer les parcours.

| Parcours depuis le titre jusqu’au dossier final | Cadence imposée de 30 images/s | Cadence imposée de 60 images/s |
|---|---:|---:|
| A, toits, nuit sèche | 69,35 s | 69,18 s |
| B, toits, nuit sèche | 287,95 s | 287,80 s |
| A, quai, pluie de fiction, quatre indices | 133,42 s | 133,35 s |
| B, quai, pluie de fiction, quatre indices | 324,38 s | 324,28 s |

**Huit réussites sur huit.** Les durées sont celles de la simulation. Les fréquences imposées ne mesurent ni la fluidité d’un téléphone ni la difficulté humaine.

- Commandes testées ensemble et séparément, dont direction + course + saut à trois doigts, glissement de course vers saut à deux pouces, changement de direction, échelle, accroupissement et interaction.
- Pause, abandon des touches maintenues, gel du temps, du son et de la simulation, Retour Android et verrouillage par notifications simulées. Reprise au module et relecture du point disque. Ouverture du dossier après A et B.
- Préférences tactiles séparées du clavier et de la manette. Vérification des limites des boutons avec trois rectangles de zone sûre simulés.
- Comparaison des APK de test 0.9.0 et 0.9.1 avec [le contrôle de mise à jour](../tests/android_upgrade.py). Même identifiant, même certificat, versionCode 9 → 10. Le contrôle refuse 9 → 9. Un processus exécutant le contenu de la 0.9.0 a sauvegardé la prise du module, les quatre indices et la porte ouverte. Un second processus exécutant la 0.9.1 a repris ce fichier et terminé sur A. Ce contrôle isole la compatibilité des données du mécanisme d’installation Android.

## Interface et performances du rendu

Les [captures du guide](ANDROID.md#captures-de-linterface) sont des images du jeu produites par [le script de capture](../tests/mobile_screens.gd) avec l’affichage OpenGL sous Linux, profil tactile actif. Accueil, options, course et pause ont été capturés pour chacune des trois tailles. Les images incluent la zone de jeu, hors bandes latérales.

| Fenêtre paysage simulée | Zone rendue | Usage |
|---|---|---|
| 2248 × 1080 | 1920 × 1080 | Profil principal à encoche, hors particularités de la barre système |
| 1280 × 720 | 1280 × 720 | Autre téléphone, écran 16:9 |
| 800 × 360 | 640 × 360 | Petit écran large, contrôles et lisibilité |

Le rendu de compatibilité utilise par défaut le profil allégé, avec échelle 3D de 0,67, interface à pleine résolution et limite à 30 images/s. Le profil détaillé vise 60 images/s. La simulation reste à 60 Hz. Sur dix positions de caméra sans interface, à 960 × 540 sous Mesa llvmpipe Linux, le nombre moyen d’appels de dessin par image est passé de 124,5 à 63,7 par temps sec et de 125,5 à 64,7 sous la pluie. Le retour au rendu détaillé rétablit les valeurs initiales. Le gain de 49 % concerne les appels de dessin uniquement.

## Appareils virtuels

Le serveur de test ne fournit pas d’accélération KVM. Les essais sur des appareils virtuels Android utilisent l’émulation processeur logicielle. La taille d’écran de 800 × 400 et la densité de 200 dpi servent à vérifier un second format de téléphone.

- **Installation de la 0.9.1 réussie sous Android 7.0 ARMv7**. Sur l’image AOSP API 24, le gestionnaire de paquets a retourné `Success`. La commande `dumpsys package` confirme l’ABI `armeabi-v7a`, la version 0.9.1 et le code 10. L’activité de lancement s’ouvre et le code natif Godot est chargé.
- **Mise à jour en place vérifiée sur un second appareil virtuel Android 7.0 ARMv7**. Les deux APK signées ont été transférées avec ADB. L’installation de la 0.9.0 puis la commande `pm install -r /data/local/tmp/Blackout-0.9.1.apk` ont retourné `Success`. Le code est passé de 9 à 10. Les champs `userId` et `firstInstallTime` sont restés identiques et `lastUpdateTime` a changé. La conservation d’une partie jouée sur Android n’a pas pu être vérifiée sur cet appareil. Le test entre processus décrit plus haut couvre la reprise du fichier de jeu.
- **Rendu sur l’émulateur**. La première configuration de SwiftShader exposait GLES 2 uniquement. Après activation de la détection dynamique, le système annonce `reqGlEsVersion=0x30000` et SurfaceFlinger indique OpenGL ES 3.0. Dans les deux cas, le pilote refuse la création du contexte 3.0 avec `EGL_BAD_CONFIG` avant la première image du jeu. Le mode graphique utilisant le pilote de l’hôte a également été essayé. Les redémarrages des services système ont empêché un lancement stable avec ce mode. L’unique mesure mémoire de cette tentative, 27 226 Kio de PSS pendant le démarrage, ne représente pas la consommation en jeu. Aucune cadence de jeu n’a pu être mesurée. La période de rafraîchissement du moniteur ne mesure pas la cadence du moteur.
- **ARM64**. Les images ARM64 API 25, 27 et 28 ont rencontré des problèmes de démarrage du système, du service audio ou du bus PCI avant tout lancement du jeu. Les versions d’émulateur disponibles refusent l’image ARM64 API 30 sur cet hôte x86-64. L’image Android 11 x86-64 avec traduction ARM a bien reçu les deux APK, mais les redémarrages des services Android ont interrompu l’installation. Le chargement sur un véritable appareil ARM64 reste à vérifier.

## Non-régression PC

La [suite complète](../tests/run.sh) passe sur une copie de travail propre. Elle inclut 721 contrôles de l’IA, 30 minutes simulées de patrouille, les 16 combinaisons météo, trajets et extractions, les huit parcours clavier ou manette simulés, 20 captures et reprises, le son et les préférences, l’ancienne sauvegarde, la reprise entre processus et la vérification des deux qualités de rendu.

Les deux exports x86-64 ont été reconstruits dans un dossier de contrôle distinct. Le premier essai Linux avec le répertoire utilisateur non accessible en écriture a signalé un échec d’enregistrement. En désignant un espace utilisateur inscriptible dans l’environnement de test, Linux et Windows sous Wine 10 terminent chacun les quatre parcours avec `BLACKOUT TEST OK`. Aucun essai Windows natif ou à la manette physique n’est revendiqué. La vérification des cinq empreintes précédentes (ZIP Windows, ZIP Linux, deux vidéos et ZIP source) réussit. Les [archives PC distribuées](VALIDATION.md) sont intactes.

## Reproduire les contrôles

Avec Godot 4.8, un répertoire utilisateur inscriptible, le JDK 17 et les outils SDK dans le chemin de recherche, partir du répertoire racine. Disposer de l’APK de test ou la [reconstruire](ANDROID.md#reconstruire-sans-toucher-aux-versions-pc). La dernière commande nécessite aussi l’ancienne APK de référence.

```bash
tests/run.sh
tools/check_apk.sh
python3 tests/packaged_android.py
python3 tests/packaged_android.py --previous builds/android/Blackout-0.9.0.apk
```

Avec un écran et le pilote de compatibilité, pour enregistrer les quatre vues dans chacun des trois formats, lancer après l’import du projet

```bash
for size in 2248x1080 1280x720 800x360; do
    godot --disable-vsync --fixed-fps 60 --resolution "$size" --audio-driver Dummy \
        --script res://tests/mobile_screens.gd -- --touch
done
```

## Essais physiques à réaliser

Aucun téléphone physique n’était connecté. Les versions Android installées restent à relever.

| Appareil | Version du système | Vérifications attendues |
|---|---|---|
| Téléphone principal à encoche | À relever | Encoche des deux côtés, sous-titres, course et saut à deux pouces, A en qualité allégée |
| Second téléphone | Modèle et version à relever | Taille des boutons, B avec pluie, comparaison des deux profils si la fluidité le permet |

Sur chacun, noter le numéro de bêta et la version Android. Tester le premier lancement en mode avion, la pause pendant une course, le verrouillage, le retour au jeu et une fermeture après le module. Vérifier la reprise et les indices avant et après la prochaine mise à jour confirmée manuellement. Signaler tout défaut de son, de fluidité ou de toucher dans les deux orientations paysage.
