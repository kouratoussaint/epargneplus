# Guide de build et de publication (Google Play)

> Rien n'est publié automatiquement. Chaque étape ci-dessous est manuelle et nécessite l'accord du porteur du projet.

## 1. Avant tout
1. Valider : nom commercial « Épargne+ » (recherche d'antériorité), identifiant `com.fasosoft.epargneplus` (définitif après la première publication), recadrage du mot-symbole (D-U2), décisions 🔒 de `docs/DECISIONS.md`.
2. Recette sur appareils réels (voir `RAPPORT_RECETTE.md`, section « À faire sur appareil ») : Android 7 (API 24), Android 13/14+, dernière version, un entrée de gamme et un S22 Ultra (ou équivalent).
3. Vérifier les exigences Play du moment (niveau d'API cible minimum, politique des applications financières, déclaration de sécurité des données).

## 2. Clé d'upload (une seule fois, hors dépôt)
```bash
keytool -genkey -v -keystore ~/secure/epargneplus-upload.jks -keyalg RSA -keysize 4096 -validity 10000 -alias upload
```
Conserver la clé et ses mots de passe dans un gestionnaire de secrets. Activer **Play App Signing** (Google conserve la clé d'application).
Créer `android/key.properties` localement (ignoré par git), ou injecter en CI via secrets (`KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`) uniquement sur la branche protégée, jamais sur les PR externes.

## 3. Version
`pubspec.yaml` → `version: X.Y.Z+N` : `versionName` sémantique, `versionCode` N **strictement croissant**. Mettre à jour `CHANGELOG.md`, taguer `vX.Y.Z`.

## 4. Build
```bash
flutter clean && flutter pub get
flutter analyze && flutter test
flutter build appbundle --release --flavor play   # build/app/outputs/bundle/playRelease/app-play-release.aab
```
**Toujours la variante `play`** : la variante `github` contient la mise à jour intégrée (téléchargement et installation
d'APK), interdite par le règlement Play (« Device and Network Abuse » : une application distribuée sur Play ne se met à
jour que par Play) et la permission `REQUEST_INSTALL_PACKAGES`, réservée à d'autres usages.
Contrôles : `aapt dump permissions` (pas d'INTERNET, pas de REQUEST_INSTALL_PACKAGES, pas d'alarme exacte — vérifié
aussi par la CI), taille, démarrage hors ligne, `bundletool` pour un test local d'installation.
La clé d'upload Play est distincte de la clé de publication des APK GitHub (`docs/PUBLICATION_MISES_A_JOUR.md`).

## 5. Fiche Play Console
- Catégorie : Finance (outil de planification). Préciser : *aucune transaction, aucun conseil en investissement, aucun rendement*.
- **Sécurité des données** : aucune donnée collectée ni partagée ; données stockées localement ; chiffrement en transit : sans objet (aucun transfert) ; l'utilisateur peut supprimer ses données (suppression de projet, effacement complet).
- Politique de confidentialité : publier une page reprenant l'écran « Confidentialité » (URL obligatoire même sans collecte).
- Public cible : adultes ; pas de publicité ; pas d'achats intégrés.
- Captures : à réaliser sur appareil/émulateur Android (non produites dans l'environnement de développement).
- Autorisations déclarées : notifications, démarrage (reprogrammation des rappels), biométrie.

## 6. Déploiement
Test interne → test fermé (≥ 12 testeurs pendant 14 jours si compte personnel récent, selon règles Play en vigueur) → production progressive. Surveiller « Android vitals » (plantages, ANR) — aucune télémétrie propre à l'application.

## 7. CI GitHub (dépôt kouratoussaint/epargneplus)
`.github/workflows/ci.yml` : Flutter 3.50.2 épinglé, Java 17, `pub get`, format, analyse, tests, APK debug (variante github) en artefact, build release de la variante play avec contrôle des permissions. `.github/workflows/release.yml` : publication des APK sur tag `vX.Y.Z` (voir `docs/PUBLICATION_MISES_A_JOUR.md`). Permissions minimales (`contents: read`). Actions épinglées par SHA complet (version en commentaire), `persist-credentials: false` ; `.github/dependabot.yml` propose chaque mois une PR groupée de mise à jour, à fusionner seulement si la CI est verte. Build release/AAB : workflow séparé, manuel, sur `main` protégée, secrets de signature.
