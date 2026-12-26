# Blackout sur Android — essai de la mission 01

**Fichier à ouvrir sur le téléphone** · `Blackout-0.9.2.apk` · 53 212 942 octets (50,7 Mio). La même APK convient aux deux profils d’écran prévus pour cet essai. Elle contient les deux versions ARM, 64 et 32 bits. Elle fonctionne hors ligne, sans compte, publicité ou permission Android demandée. Distribution de test en dehors de Google Play.

## Installer

1. Dans **Paramètres → À propos du téléphone**, relever le modèle et la version Android. Il faut Android 7.0 ou ultérieur, un système ARM64 ou ARMv7 et OpenGL ES 3.0. Les performances et la compatibilité des pilotes varient selon le téléphone.
2. Télécharger le fichier APK fourni avec le rapport. Laisser de la place pour la décompression des bibliothèques et les données de l’application. Ouvrir le fichier depuis **Téléchargements**.
3. Si Android demande l’autorisation d’installer cette application, vérifier la provenance et le nom du fichier. Sous Android 8 ou ultérieur, autoriser temporairement **Installer des applications inconnues** pour l’application qui ouvre le fichier, généralement le gestionnaire de fichiers ou le navigateur. Sous Android 7, le réglage **Sources inconnues** se trouve généralement dans **Sécurité**. Laisser Play Protect actif.
4. Appuyer sur **Installer**, puis **Ouvrir**. Retirer ensuite l’autorisation d’installation donnée à l’étape précédente. Aucune autorisation de stockage, micro, localisation ou réseau n’est nécessaire au jeu.
5. Tenir le téléphone à l’horizontale. Pour un premier essai à l’aveugle, choisir **Nouvelle mission** et laisser le joueur découvrir la suite. S’il existe déjà une sauvegarde à préserver, choisir **Reprendre**, puis **Pause → Rejouer l’initiation**. Confirmer le remplacement d’une sauvegarde efface la progression de la partie précédente.

En cas de refus, noter le message précis, le modèle et la version Android. Une ancienne installation portant le même identifiant et signée par une autre clé peut empêcher une mise à jour. La désinstallation efface normalement la sauvegarde locale. Conserver l’installation existante si la progression doit être gardée.

## Jouer à deux pouces

La première partie propose dix gestes et observations en situation. Les boutons à utiliser s’allument et la consigne indique le geste. Les sauts simples suffisent pour franchir les obstacles. La course suivie d’un saut reste possible. L’initiation peut être passée depuis la pause ou désactivée à l’accueil. **Rappeler l’objectif** fonctionne aussi quand les indices automatiques sont désactivés.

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

Au verrouillage ou en changeant d’application, les pressions tactiles sont relâchées et la partie se met en pause. Si Android a fermé l’application, choisir **Reprendre** pour revenir au dernier point sauvegardé. Chaque étape de l’initiation est enregistrée, puis la première cachette, le passage à Washington et la prise du module. En démarrage direct, le premier point reste au départ. Chaque téléphone conserve ses propres fichiers privés `blackout-v1.save` et `mobile.cfg`.

## Captures de l’interface

Captures sur Linux dans Godot 4.8 avec le profil tactile. Les [essais de la 0.9.2](VALIDATION-INITIATION.md) distinguent cette simulation des essais sur téléphone.

![Première consigne et commandes tactiles en paysage](android/initiation.png)

[Accueil](android/accueil.png) · [Options](android/options.png) · [Pause illustrée](android/pause.png) · [Petite fenêtre de 800 × 360](android/compact.png) · [Mission](android/jeu.png)

## Identifier le paquet de test

- Identifiant `com.soofmaax.blackout`, version `0.9.2`, code `11`, API minimale 24 et API cible 36.
- Empreinte SHA-256 du **fichier remis** `d30e90967d63becdc502da24a800164c2c7fb45f5ea724b651502ccfa17a5858`.
- Empreinte SHA-256 du **certificat de test** `aebbf7dab626ca69d214385a505e81ef65e77de94d84129ae4ac690a13edf020`. La clé privée demeure dans l’environnement de construction, hors du dépôt et du paquet.

Avec les deux fichiers téléchargés dans le même dossier, `sha256sum --check Blackout-0.9.2.apk.sha256` contrôle les octets de l’APK sous Linux. Sous Windows, utiliser `Get-FileHash .\Blackout-0.9.2.apk -Algorithm SHA256` dans PowerShell et comparer à l’empreinte du fichier. Une reconstruction peut changer l’empreinte.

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

## Organiser les essais

Le [journal des versions](BETA-ANDROID.txt) est inclus dans `Blackout-0.9.2-testeurs.zip`. La [préversion publique 0.9.0](https://github.com/Soofmaax/Gametest/releases/tag/v0.9.0) sert de référence pour la migration. Les deux versions suivantes conservent sa clé et son identifiant. Le jeu reste hors ligne et ne télécharge aucune mise à jour.

1. Communiquer aux testeurs le numéro et l’empreinte de l’APK proposée. À l’accueil, le numéro installé est visible depuis la 0.9.1.
2. Sur chaque appareil, ouvrir l’APK plus récente et confirmer **Mettre à jour**. Ne pas désinstaller l’ancienne ni effacer ses données.
3. Vérifier le numéro à l’accueil puis **Reprendre** et les options. Les sauvegardes restent indépendantes entre appareils.

### Préparer une mise à jour

Conserver `com.soofmaax.blackout` et la clé de développement originale. Pour continuer cette série, le propriétaire doit conserver une sauvegarde privée chiffrée de la clé avec un accès séparé au mot de passe avant de retirer l’environnement de construction. La perte de cette clé empêcherait la mise à jour en place. Ne jamais transmettre ces secrets aux testeurs.

Augmenter `version/code` dans le préréglage Android à chaque version distribuée. Mettre à jour `config/version` dans `project.godot`, le nom de fichier de `export_path` et la notice. Le champ `version/name` vide reprend automatiquement la version du projet, qui commande aussi le badge d’accueil. Comparer les deux fichiers avec le [test de mise à jour](../tests/android_upgrade.py) avant distribution, puis vérifier sur un appareil la conservation du point de reprise.

Après avoir vérifié l’empreinte de l’APK de référence, la commande suivante prépare l’archive de la nouvelle version. Elle refuse un changement de signature, un code qui ne progresse pas ou une notice qui ne mentionne pas la bonne empreinte. Elle ne téléverse aucun fichier.

```bash
tools/package_beta.sh builds/android/Blackout-0.9.0.apk
```
