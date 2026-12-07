# Publication des APK et mise à jour intégrée

Concerne la variante **github** (APK diffusé hors Google Play). La variante **play** n'a ni Internet ni mise à jour intégrée.

## Fonctionnement côté application
1. À chaque ouverture (au plus toutes les 15 minutes, réglage « Vérifier à chaque ouverture » dans Profil > Mises à jour,
   activé par défaut), l'application lit
   `https://github.com/kouratoussaint/epargneplus/releases/latest/download/update.json`.
   Requête GET anonyme, sans cookie ni identifiant ; seuls github.com et ses hôtes de fichiers sont acceptés, en HTTPS,
   redirections comprises. Hors connexion : rien n'est affiché.
2. Si `versionCode` est supérieur à celui de l'application installée : bannière sur l'Accueil (masquable) et point citron
   sur Profil > Mises à jour, avec les nouveautés, la date et la taille.
3. « Télécharger » (sur accord uniquement) : l'APK de l'architecture du téléphone (arm64-v8a, armeabi-v7a, x86_64, sinon
   universel) est téléchargé dans le cache privé. Contrôles : taille exacte, empreinte SHA-256 publiée, nom du paquet,
   numéro de version, **signataire identique à l'application installée**. Un fichier déjà complet et vérifié n'est pas
   re-téléchargé. Tout échec supprime le fichier.
4. « Installer la mise à jour » : l'APK est confié à l'installateur Android (confirmation de l'utilisateur). La première
   fois, Android demande d'autoriser Épargne+ à installer des applications ; l'écran l'explique et ouvre le réglage.
   Les données sont conservées (mise à jour sur place).

## Clé de publication
- Clé RSA 4096 dédiée, alias `epargneplus`, valide jusqu'en 2056. Empreinte SHA-256 du certificat :
  `27:1B:4F:4A:DA:C3:6B:CC:B2:34:52:51:56:7E:D9:F9:AB:98:03:57:47:09:C0:43:E0:B5:B1:B4:F2:1D:E6:0E`
  (aussi dans `android/release-cert.sha256` ; le script de publication refuse tout APK signé autrement).
- **Ne jamais la perdre** : sans elle, aucune mise à jour ne peut s'installer par-dessus les versions existantes
  (les utilisateurs devraient sauvegarder, désinstaller et réinstaller). En garder deux copies hors ligne, avec le mot de passe
  dans un gestionnaire de mots de passe. Elle n'est jamais versionnée.
- Elle est distincte de la clé d'upload Google Play.

## Publier une version
1. `pubspec.yaml` : `version: X.Y.Z+N` (N strictement croissant), `CHANGELOG.md`, notes courtes destinées aux utilisateurs
   dans `release-notes/X.Y.Z.md` (affichées dans l'application et sur la page de la Release).
2. Tests, analyse, format.
3. **Automatique (recommandé)** : sur github.com, Releases > Draft a new release > tag `vX.Y.Z` (« Create new tag on
   publish ») sur la branche voulue > Publish release ; ou pousser le tag `vX.Y.Z`. Le workflow `Publication` construit
   les 4 APK, vérifie la signature et le versionCode, génère `update.json` et `SHA256SUMS.txt` et les ajoute à la Release
   (environ 15 minutes ; tant que `update.json` n'est pas joint, l'application considère qu'elle est à jour).
   Prérequis : les secrets ci-dessous.
4. **Manuel** (poste disposant de la clé) :
   ```bash
   export EPARGNE_KEYSTORE_PATH=/chemin/epargneplus-release.jks EPARGNE_KEYSTORE_PASSWORD=… EPARGNE_KEY_ALIAS=epargneplus
   export TARGET_COMMIT=$(git rev-parse HEAD)
   tool/publish_release.sh            # --dry-run pour construire et vérifier sans publier
   ```

5. **Relancer une publication** (échec, Release incomplète) : Actions › Publication › Run workflow, branche `main`,
   tag `vX.Y.Z`. Le workflow complète la Release existante avec le code de la branche choisie.

Contrôle du signataire : `tool/apk_cert_sha256.py` lit le certificat dans le bloc de signature APK v2/v3 (indépendant
du format de sortie d'apksigner, qui varie selon les build-tools) ; `apksigner verify` valide la signature.

## Secrets GitHub (une fois)
Dépôt > Settings > Secrets and variables > Actions > New repository secret :

| Nom | Valeur |
|---|---|
| `EPARGNE_KEYSTORE_BASE64` | contenu du fichier `epargneplus-release.jks.base64` (clé encodée en base64, une ligne) |
| `EPARGNE_KEYSTORE_PASSWORD` | mot de passe de la clé |
| `EPARGNE_KEY_ALIAS` | `epargneplus` |

Sans ces secrets, le workflow `Publication` s'arrête sans erreur (publication manuelle seulement).

## Liens directs
- Page de la dernière version : `https://github.com/kouratoussaint/epargneplus/releases/latest`.
- APK d'une version : `https://github.com/kouratoussaint/epargneplus/releases/download/vX.Y.Z/EpargnePlus-X.Y.Z-<abi>.apk`
  (`arm64-v8a` pour la plupart des téléphones, `armeabi-v7a` pour les anciens, `universal` pour tous).
- Le dépôt étant public, les APK sont téléchargeables par toute personne qui a le lien.

## Limites connues
- Installation et contrôle de signature côté Android non éprouvés sur appareil (aucun émulateur dans l'environnement de
  développement) : le premier passage de X.Y.Z à X.Y.Z+1 est à observer sur un vrai téléphone.
- Android 7 (API 24–25) : l'autorisation « Sources inconnues » est un réglage global ; l'application ne peut pas la lire et
  laisse l'installateur la demander.
