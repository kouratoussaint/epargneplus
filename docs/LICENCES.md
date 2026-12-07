# Inventaire des ressources et licences

## Ressources propres au projet
| Ressource | Source | Auteur | Type / licence | Date | Attribution |
|---|---|---|---|---|---|
| `brand/master/logo-officiel-original.png` | Dossier de transmission (master utilisateur) | Porteur du projet | Propriété du porteur | 06/12/2026 | — |
| `assets/brand/logo_*.png`, `android/.../mipmap-*/ic_launcher*` | Dérivés du master par `tool/logo_derive.py` et `tool/make_brand.py` (retrait des seuls ornements d'angle, redimensionnement proportionnel) | idem | idem | 06/12/2026 | — |
| `assets/illustrations/*.svg` (21) | `tool/make_illustrations.py` | Créées pour Épargne+ | Propriété du porteur | 06/12/2026 | — |
| `assets/sounds/*.ogg` (10), `res/raw/reminder.ogg` | `tool/make_sounds.py` (synthèse, aucun échantillon tiers) | Créés pour Épargne+ | Propriété du porteur | 06/12/2026 | — |
| `res/drawable/ic_stat_epargne.xml` | Tracé vectoriel générique (cercles concentriques) | Créé pour Épargne+ | Propriété du porteur | 06/12/2026 | — |

## Ressources tierces embarquées
| Ressource | Source | Licence | Attribution |
|---|---|---|---|
| Plus Jakarta Sans (instances statiques 400–800 générées depuis la police variable) | github.com/google/fonts `ofl/plusjakartasans` | SIL Open Font License 1.1 (aucun nom de police réservé déclaré) | `assets/licenses/PlusJakartaSans-OFL.txt`, affichée dans « Licences » |
| Material Icons | SDK Flutter | Apache 2.0 | Page des licences |
| SQLite (libsqlite3.so précompilée par `sqlite3.dart`) | sqlite.org | Domaine public | — |

## Dépendances Dart (pub.dev)
Toutes gratuites, licences permissives (BSD-3, MIT, Apache-2.0) ; la page « Licences » de l'application les liste
automatiquement : flutter_riverpod, go_router, drift, sqlite3, path_provider, path, intl, shared_preferences,
flutter_secure_storage, local_auth, fl_chart, flutter_local_notifications, timezone, flutter_timezone, audioplayers,
pdf, share_plus, file_picker, uuid, cryptography, flutter_svg, collection, material_ui. Outils de dev : build_runner,
drift_dev, flutter_lints, crypto. Versions exactes : `pubspec.lock`.

À revérifier avant publication : licences transitives (`flutter pub deps`), notice des bibliothèques natives Android
(AndroidX, desugar_jdk_libs : Apache 2.0).
