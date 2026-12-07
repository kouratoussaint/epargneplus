# Épargne+

**Planifiez. Épargnez. Réalisez.** — application Android (Flutter) de planification et de suivi d'épargne par projet,
hors ligne, en français, FCFA (XOF) par défaut. Épargne+ **ne détient ni ne transfère aucun argent** : l'utilisateur
déclare l'épargne qu'il met de côté lui-même ; les échéances sont des prévisions.

| | |
|---|---|
| Identifiant Android | `com.fasosoft.epargneplus` (définitif après la première publication) |
| SDK | minSdk 24 · targetSdk 36 · compileSdk 37 |
| Chaîne | Flutter 3.50.2 (stable, 5 déc. 2026) · Dart 3.14.2 · AGP 9.3.1 · Gradle 9.5 · JDK 17+ (testé avec 21) |
| Réseau | aucun appel réseau, aucune permission INTERNET en release, aucune télémétrie |

## Prérequis

- Flutter **3.50.2** stable (`flutter --version`), Android SDK avec plateforme 37 et build-tools 36+, NDK 28.2 (installé automatiquement par Gradle).
- JDK 17 ou 21.
- Accès aux dépôts pub.dev, Google Maven, Maven Central et aux releases GitHub de `sqlite3.dart`
  (la bibliothèque SQLite native précompilée est téléchargée par le hook de build du paquet `sqlite3`, empreintes vérifiées).

## Installation et commandes

```bash
flutter pub get
dart run build_runner build            # régénère lib/database/app_database.g.dart (versionné)
flutter analyze
dart format --output=none --set-exit-if-changed lib test
flutter test                            # 162 tests : moteur, base, services, mise à jour, widgets, rendus
flutter build apk --debug --flavor github                 # APK de test (variante APK direct)
flutter build apk --release --flavor play                 # variante Google Play (hors ligne)
tool/publish_release.sh --dry-run                         # 4 APK signés + update.json (voir ci-dessous)
```

Deux variantes Android :

| Variante | Distribution | Internet | Mise à jour |
|---|---|---|---|
| `github` (défaut) | APK des Releases GitHub | oui, uniquement pour vérifier/télécharger les mises à jour | intégrée (Profil > Mises à jour) |
| `play` | Google Play | **aucune permission** | par le Store (l'auto-mise à jour est interdite sur Play) |

Publication d'une version APK et chaîne de mise à jour : `docs/PUBLICATION_MISES_A_JOUR.md`.

Signature de publication : variables `EPARGNE_KEYSTORE_PATH`, `EPARGNE_KEYSTORE_PASSWORD`, `EPARGNE_KEY_ALIAS`
(CI, poste de publication) ou `android/key.properties` (jamais versionné) :

```properties
storeFile=/chemin/securise/epargneplus-upload.jks
storePassword=…
keyAlias=upload
keyPassword=…
```

puis `flutter build appbundle --release --flavor play`. Sans clé, **aucun AAB publiable n'est produit** (voir `docs/GUIDE_PUBLICATION.md`).

## Architecture

```
lib/
  app/            bootstrap, routeur (GoRouter + StatefulShellRoute 5 onglets), coquille, retour Android, services
  core/
    engine/       moteur de calcul PUR (dates civiles, 3 simulateurs, réajustement, registre, indicateurs, paliers)
    dates/ money/ dates civiles (jour julien), formats français, devises ISO sans conversion
    backup/       sauvegarde chiffrée (AES-256-GCM, PBKDF2) et restauration transactionnelle
    notifications/ planification pure des rappels + service Android (alarmes inexactes)
    security/     verrou PIN (PBKDF2 salé, essais limités), biométrie, inactivité
    feedback/     service unique sons + vibrations (désactivés par défaut)
    prefs/        préférences non sensibles, politique de mouvement
  database/       schéma Drift/SQLite (montants INTEGER en unités mineures, FK RESTRICT, CHECK, index)
  design_system/  tokens normatifs (clair/sombre), thème, composants réutilisables
  features/       onboarding, home, projects, ledger, simulator, tracking, notifications, settings
assets/           brand (dérivés du logo), illustrations SVG originales, sons OGG originaux, police OFL
brand/master/     logo officiel original (octet pour octet, vérifié par test SHA-256)
tool/             scripts de dérivation du logo, des illustrations et des sons
test/             engine/ db/ services/ widget/ (+ helpers)
docs/             matrice exigences/tests, décisions, recette, publication, licences, guide utilisateur
```

Règles : le moteur n'a aucune dépendance Flutter ni base ; toutes les valeurs affichées (net, progression, retard,
totaux) dérivent du registre via ce moteur unique ; aucun solde redondant n'est stocké ; les écritures sont atomiques
et idempotentes ; sons et notifications ne sont déclenchés qu'après commit.

## Migrations

`AppDatabase.schemaVersion = 1`. Toute évolution : incrémenter la version, ajouter l'étape dans `migration.onUpgrade`
(`if (from < N)`), ajouter un test de migration qui ouvre une base de la version précédente. Une base plus récente que
l'application est refusée explicitement.

## Limites connues (MVP)

- La base SQLite locale **n'est pas chiffrée au repos** (sandbox Android, exclue des sauvegardes système ; le verrou
  protège l'interface). Les sauvegardes exportées, elles, sont chiffrées. SQLCipher / SQLite3MultipleCiphers est
  disponible via le hook `sqlite3` : à évaluer (migration + restauration) avant de l'annoncer.
- Rappels inexacts : Android peut les décaler sous restrictions de batterie (expliqué dans l'application).
- Aucune capture sur émulateur Android n'a pu être produite dans l'environnement de développement (pas de KVM) :
  voir `docs/RAPPORT_RECETTE.md` pour la liste des vérifications à faire sur appareil.
- Le mot-symbole utilisé dans les en-têtes compacts est un recadrage du master (sans slogan) : **à valider**.

## Licences

Code : propriétaire (à définir par le porteur du projet). Police Plus Jakarta Sans : SIL OFL 1.1. Illustrations et sons :
créations originales pour Épargne+. Icônes : Material Icons (Apache 2.0). Détail : `docs/LICENCES.md`.
