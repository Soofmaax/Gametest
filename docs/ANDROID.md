# Blackout sur Android — essai de la mission 01

**Fichier à ouvrir sur le téléphone** · `Blackout-0.9.1.apk` · 52 939 353 octets (50,5 Mio). La même APK convient aux deux profils d’écran prévus pour cet essai. Elle contient les deux versions ARM, 64 et 32 bits. Elle fonctionne hors ligne, sans compte, publicité ou permission Android demandée. Distribution de test en dehors de Google Play.

## Installer

1. Dans **Paramètres → À propos du téléphone**, relever le modèle et la version Android. Il faut Android 7.0 ou ultérieur, un système ARM64 ou ARMv7 et OpenGL ES 3.0. Les performances et la compatibilité des pilotes varient selon le téléphone.
2. Télécharger le fichier APK fourni avec le rapport. Laisser de la place pour la décompression des bibliothèques et les données de l’application. Ouvrir le fichier depuis **Téléchargements**.
3. Si Android demande l’autorisation d’installer cette application, vérifier la provenance et le nom du fichier. Sous Android 8 ou ultérieur, autoriser temporairement **Installer des applications inconnues** pour l’application qui ouvre le fichier, généralement le gestionnaire de fichiers ou le navigateur. Sous Android 7, le réglage **Sources inconnues** se trouve généralement dans **Sécurité**. Laisser Play Protect actif.
4. Appuyer sur **Installer**, puis **Ouvrir**. Retirer ensuite l’autorisation d’installation donnée à l’étape précédente. Aucune autorisation de stockage, micro, localisation ou réseau n’est nécessaire au jeu.
5. Tenir le téléphone à l’horizontale. Choisir **Nouvelle mission**. Partir à gauche vers Main Street. Après la prise du module, revenir vers la droite et utiliser **Agir** près du combiné qui sonne.

En cas de refus, noter le message précis, le modèle et la version Android. Une ancienne installation portant le même identifiant et signée par une autre clé peut empêcher une mise à jour. La désinstallation efface normalement la sauvegarde locale. Conserver l’installation existante si la progression doit être gardée.

## Jouer à deux pouces

| Commande | Geste |
|---|---|
| Marcher | Maintenir ← ou →. On peut glisser d’un côté à l’autre. |
| Échelle | Maintenir ↑ ou ↓ à portée. |
| Sprinter ou avancer discrètement | Garder **Courir** ou **Accroupi** enfoncé en avançant. |
| Sauter | Toucher **Saut**. Glisser de **Courir** vers **Saut** permet de conserver sa vitesse. On peut aussi appuyer avec un troisième doigt. |
| Utiliser un objet | Toucher **Agir** pour interagir, pousser le chariot, se cacher ou sortir, relever un indice ou décrocher. |
| Pause | Toucher Ⅱ en haut à droite ou utiliser Retour en jeu. Choisir **Continuer** pour repartir. |

En bas de l’écran, la zone centrale reste disponible pour les sous-titres et les actions proposées. Les boutons s’adaptent à la zone sûre signalée par Android. Le jeu conserve son cadrage 16:9 pour ne pas révéler davantage de patrouilles sur les écrans larges. Des bandes latérales sont normales.

**Options** permet de conserver les graphismes allégés, d’activer les repères visuels et de régler les voix, les sous-titres, les flashs et la stéréo. Changer la météo concerne la prochaine nouvelle partie. Un point de reprise mémorise la météo et les indices qu’il contenait.

Au verrouillage ou en changeant d’application, les pressions tactiles sont relâchées et la partie se met en pause. Si Android a fermé l’application, choisir **Reprendre** pour revenir au dernier point sauvegardé. Il y en a trois, au départ, après la première patrouille et lors de la prise du module. Chaque téléphone conserve ses propres fichiers privés `blackout-v1.save` et `mobile.cfg`.

## Captures de l’interface

Rendus du projet dans Godot 4.8 avec le profil tactile, sur une fenêtre 1280 × 720 sous Linux. Les commandes ambre sont réellement maintenues dans le test. Les [résultats des essais Android](VALIDATION-ANDROID.md) sont consignés séparément.

![Déplacement vers les voisins avec les commandes de course et de direction activées](android/jeu.png)

[Accueil](android/accueil.png) · [Options](android/options.png) · [Pause](android/pause.png) · [Petite fenêtre de 800 × 360](android/compact.png)

## Identifier le paquet de test

- Identifiant `com.soofmaax.blackout`, version `0.9.1`, code `10`, API minimale 24 et API cible 36.
- Empreinte SHA-256 du **fichier remis** `87f3e429764fea92defddc3c706d33e08437cd1b2f6807fc183c178b26bde87a`.
- Empreinte SHA-256 du **certificat de test** `aebbf7dab626ca69d214385a505e81ef65e77de94d84129ae4ac690a13edf020`. La clé privée demeure dans l’environnement de construction, hors du dépôt et du paquet.

Avec les deux fichiers téléchargés dans le même dossier, `sha256sum --check Blackout-0.9.1.apk.sha256` contrôle les octets de l’APK sous Linux. Sous Windows, utiliser `Get-FileHash .\Blackout-0.9.1.apk -Algorithm SHA256` dans PowerShell et comparer à l’empreinte du fichier. Une reconstruction peut changer l’empreinte.

## Reconstruire sans toucher aux versions PC

Utiliser Godot 4.8 stable standard et ses [modèles Android officiels](https://github.com/godotengine/godot-builds/releases/tag/4.8-stable), un JDK 17 et les [outils du SDK Android](https://developer.android.com/tools). Configurer les chemins du JDK et du SDK dans les paramètres de l’éditeur Godot, section Export → Android. La construction de référence a utilisé les outils de plateforme 37.0.3, `platforms;android-36`, `build-tools;36.0.0`, `build-tools;36.1.0` et `cmdline-tools;latest`. Le modèle standard contient déjà les bibliothèques natives. Le préréglage n’emploie pas de projet Gradle personnalisé.

Le script attend les trois variables de signature de Godot. Exemple sous Bash pour une clé de développement locale distincte. Sauvegarder la clé et le mot de passe de façon privée pour les mises à jour de la même installation. Une nouvelle clé produit une identité de signature différente.

```bash
export ANDROID_HOME="$HOME/Android/Sdk"
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$HOME/.local/share/blackout-test/identity.p12"
export GODOT_ANDROID_KEYSTORE_RELEASE_USER="blackout-test"
mkdir -p "$(dirname "$GODOT_ANDROID_KEYSTORE_RELEASE_PATH")"
read -rs -p "Mot de passe de la clé : " GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD
export GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD
if [[ ! -e "$GODOT_ANDROID_KEYSTORE_RELEASE_PATH" ]]; then
    keytool -genkeypair -storetype PKCS12 -keyalg RSA -keysize 3072 -validity 10000 \
      -keystore "$GODOT_ANDROID_KEYSTORE_RELEASE_PATH" \
      -alias "$GODOT_ANDROID_KEYSTORE_RELEASE_USER" \
      -storepass:env GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD \
      -dname "CN=Blackout Test, O=Gametest"
fi
tools/export_android.sh
unset GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD
```

Le script exporte dans `builds/android/`, contrôle l’APK avec [check_apk.sh](../tools/check_apk.sh) et écrit son empreinte. Seul le fichier APK est nécessaire sur le téléphone. Les archives Windows et Linux gardent leurs propres préréglages et chemins.

## Organiser la bêta privée

Le [journal des versions et mode d’emploi](BETA-ANDROID.txt) est aussi fourni en texte dans `Blackout-0.9.1-testeurs.zip`, avec l’APK et son empreinte. La 0.9.0 remise en avance sert aussi au contrôle de mise à jour. Elle n’affiche pas son numéro à l’accueil. Installer la 0.9.1 directement par-dessus. Pour un premier essai, prendre la dernière version disponible. **Le lien de remise dans la conversation ne constitue pas un hébergement permanent.** Aucun fichier n’a été publié sur un hébergeur externe et aucune invitation au dépôt n’est nécessaire.

1. Remettre le ZIP aux testeurs par un canal privé existant. Autre possibilité à valider pour un lien stable gratuit, utiliser un dossier dans son propre espace de stockage déjà disponible. Limiter la lecture aux comptes désignés, désactiver le partage public et vérifier le refus d’accès depuis une session non autorisée. Y déposer uniquement l’archive de test et sa notice.
2. À chaque nouvelle bêta, conserver le même dossier privé et remplacer la version proposée. Prévenir les deux testeurs par le canal convenu avec le numéro, les changements, le lien et l’empreinte SHA-256. Le numéro installé s’affiche en haut à droite de l’accueil. Le jeu ne tente aucune connexion et n’envoie aucune notification.
3. Sur chaque appareil, ouvrir l’APK plus récente et confirmer **Mettre à jour**. Ne pas désinstaller l’ancienne ni effacer ses données. Vérifier le numéro à l’accueil puis **Reprendre** et les options. Les sauvegardes restent indépendantes entre appareils.

### Préparer une mise à jour

Conserver `com.soofmaax.blackout` et la clé de développement originale. Pour continuer cette série, le propriétaire doit conserver une sauvegarde privée chiffrée de la clé avec un accès séparé au mot de passe avant de retirer l’environnement de construction. La perte de cette clé empêcherait la mise à jour en place. Ne jamais transmettre ces secrets aux testeurs.

Augmenter `version/code` dans le préréglage Android à chaque version distribuée. Mettre à jour `config/version` dans `project.godot`, le nom de fichier de `export_path` et la notice. Le champ `version/name` vide reprend automatiquement la version du projet, qui commande aussi le badge d’accueil. Comparer les deux fichiers avec le [test de mise à jour](../tests/android_upgrade.py) avant distribution, puis vérifier sur un appareil la conservation du point de reprise.

Après avoir vérifié l’empreinte de l’APK de référence, la commande suivante prépare l’archive de la nouvelle version. Elle refuse un changement de signature, un code qui ne progresse pas ou une notice qui ne mentionne pas la bonne empreinte. Elle ne téléverse aucun fichier.

```bash
tools/package_beta.sh builds/android/Blackout-0.9.0.apk
```
