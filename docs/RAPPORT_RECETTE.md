# Rapport de recette — Épargne+ 1.1.0 (3)

Date : 7 décembre 2026. Rapport factuel : seuls les résultats réellement obtenus sont indiqués.

## Environnement
| Élément | Valeur |
|---|---|
| Machine | Linux x86_64, 2 vCPU, 7,8 Go RAM, **sans KVM** (aucun émulateur Android exécutable) |
| Flutter / Dart | 3.50.2 stable / 3.14.2 (analytics désactivées) |
| Android | SDK plateforme 37, build-tools 36.1, NDK 28.2, AGP 9.3.1, Gradle 9.5, JDK 21 |
| Tests | `flutter test` (VM Dart + moteur de rendu de test Flutter, SQLite natif réel via le hook `sqlite3`) |

## Résultats globaux
| Contrôle | Résultat |
|---|---|
| `dart format --set-exit-if-changed lib test` | OK |
| `flutter analyze` | **0 problème** |
| `flutter test` (local) | **162 tests, 162 réussis, 0 échec** (moteur 46, base 16, services 33 dont 17 de mise à jour, widgets 59 dont 6 barre de navigation et 4 parcours de mise à jour, rendus de référence 9) |
| `flutter build apk --debug` | OK (`com.fasosoft.epargneplus`, minSdk 24, targetSdk 36, compileSdk 37) |
| `flutter build apk --release` | OK — universel ~78 Mo (3 ABI) et APK par ABI ; **signé avec la clé de debug** (aucune clé de publication fournie) |
| Permissions release (`aapt dump permissions`) | RECEIVE_BOOT_COMPLETED, POST_NOTIFICATIONS, USE_BIOMETRIC, USE_FINGERPRINT (via local_auth), VIBRATE. **Aucune INTERNET**, aucune alarme exacte |
| AAB signé | **Non produit** : aucune clé fournie de façon sécurisée (bloquant de publication assumé) |
| Captures sur émulateur Android | **Non produites** : pas de virtualisation matérielle. Remplacées par 26 rendus de l'application réelle générés par le moteur Flutter (`test/screenshots/goldens/`), qui ne valent pas recette sur appareil |

Défauts trouvés et corrigés pendant la recette automatisée : blocage du splash (fournisseur Riverpod 3 mis en pause sans écoute), débordements à 320 dp / texte ×1,5–2 (puces de statut, tuiles, tri, échéancier, légende du graphique, listes avec montants), montants coupés au milieu de « FCFA », indicateur de chargement qui tournait pendant les boîtes de confirmation, étiquette d'axe superposée, fond blanc du logo visible sur fond bleuté.

## Tests d'acceptation (06-recette.md)
✅ automatisé et réussi · 🟡 couvert partiellement en automatique, complément sur appareil requis · ⏳ à faire sur appareil

| ID | Statut | Preuve |
|---|---|---|
| T01 | ✅ | `engine/simulation_test` — 50 000 × 12, somme exacte |
| T02 | ✅ | 334 + 334 + 332 |
| T03 | ✅ | 16 échéances, fin 15/05/2028 ; aussi via l'interface (parcours complet) |
| T04 | ✅ | 1 900 000, hypothèse « aucun intérêt » |
| T05 | ✅ | montant et durée : reste 0, objectif déjà atteint |
| T06 | ✅ | `ZeroContributionError` |
| T07 | ✅ | `WindowTooShortError` + propositions (premier versement immédiat / reporter la date) dans les formulaires |
| T08 | ✅ | 31/01/2028 → 29/02 → 31/03 → 30/04 ; trimestriel et annuel |
| T09 | ✅ | jour cible inclus |
| T10 | ✅ | erreur par défaut, déduplication explicite sur demande |
| T11 | ✅ | 56 250 / mois sur 8 échéances, ou 9 × 50 000 (fin +31 j) |
| T12 | ✅ | clé d'idempotence (base, appels concurrents) + bouton anti double appui (widget) |
| T13 | ✅ | retrait > solde et rétrodaté négatif refusés, registre intact (moteur + base) |
| T14 | ✅ | annulation tracée, net recalculé, pas de double annulation |
| T15 | ✅ | atteint → retrait → actif → re-versement → atteint, une seule célébration à 100 % |
| T16 | ✅ / 🟡 | totaux par devise (moteur) ; sélection de devise dans Suivi non testée en widget |
| T17 | ✅ | pause/reprise/archivage (base) ; rappels supprimés en pause (planificateur) |
| T18 | ✅ | 39,73 % (~40 %), 14 700 000 / 37 000 000, aucune valeur fictive (moteur + écran d'accueil) |
| T19 | 🟡 | aucun client réseau dans le code (test), pas d'INTERNET en release (aapt) ; ⏳ démarrage en mode avion sur appareil |
| T20 | ✅ | base fichier fermée/rouverte, rejouage de la même opération = doublon détecté |
| T21 | ✅ | retour sous-route, recherche conservée |
| T22 | ✅ / ⏳ | modale fermée seule ; clavier : fermé par Android avant l'application (à vérifier sur appareil) |
| T23 | ✅ | Enregistrer le brouillon / Abandonner / Continuer, brouillon relu |
| T24 | ✅ | racine d'un autre onglet → Accueil |
| T25 | ✅ | snackbar puis `SystemNavigator.pop` à 1,9 s (jamais `exit(0)`) |
| T26 | ✅ | 2,1 s → nouveau premier appui |
| T27 | ✅ / ⏳ | geste prédictif simulé par le canal système (début, progression, annulation) ; ⏳ Android 13/14+ geste et 3 boutons |
| T28 | ✅ | changement d'onglet → compteur remis à zéro |
| T29 | ✅ | réduction système → transitions neutres, pas d'animations/célébrations, informations intactes |
| T30 | ✅ / ⏳ | sons désactivés par défaut, anti-rebond, vibrations désactivables ; ⏳ mode silencieux / Ne pas déranger |
| T31 | ✅ | erreur SQLite injectée : rollback, message, aucun son de succès (base + écran) |
| T32 | 🟡 | calendrier indépendant des notifications ; ⏳ refus réel de la permission Android 13+ |
| T33 | 🟡 | réconciliation idempotente, identifiants stables, réajustement et pause (planificateur) ; ⏳ redémarrage et changement de fuseau réels |
| T34 | ✅ | aller-retour chiffré, mauvais mot de passe refusé |
| T35 | ✅ | octets aléatoires, JSON étranger, version future, en-tête modifié, données altérées, schéma inconnu, solde négatif : refus, base intacte |
| T36 | ✅ / ⏳ | PBKDF2, essais limités, attente progressive, inactivité, garde de route ; ⏳ masquage dans l'aperçu des tâches (FLAG_SECURE) |
| T37 | 🟡 | libellés sémantiques, texte ×2 sans débordement ; ⏳ parcours TalkBack réel |
| T38 | ✅ / ⏳ | 320 dp, 15 écrans, montants de 999 999 999 999 ; ⏳ clavier affiché sur appareil |
| T39 | ✅ | thème sombre, logo sur cartouche non recoloré, contrastes calculés (texte ≥ 7:1 dans les deux thèmes, bouton ≥ 6,4:1) |
| T40 | ✅ | CI GitHub `kouratoussaint/epargneplus`, exécution 47725731384 : format, analyse, 102 tests, APK debug publié en artefact (8 min 32 s) |

## Itération 1.0.1 — retours du porteur (7 décembre 2026)
| Retour | Cause / changement | Vérification |
|---|---|---|
| Retour depuis Versement → Accueil au lieu du projet | Transition prédictive Flutter : l'écran du dessus de chaque onglet (navigateurs imbriqués) s'abonnait au geste, un seul geste dépilait plusieurs écrans. Transition « fade forwards » (décision U8) ; étape 2 du nouveau projet → étape 1 ; formulaires protégés inchangés | `navigation_paths_test.dart` : 14 parcours × 2 modes (bouton, geste prédictif simulé `startBackGesture`/`commitBackGesture`) + tests existants : 35 réussis |
| Dates en JJ/MM/AAAA | Formateur unique ; formats longs supprimés ; CSV/PDF alignés (M14) | Tests de format, CSV `01/02/2027;18:42;`, rendus régénérés |
| Opérations datées avec heure | Colonne `effective_time` (schéma v2, migration), champ Heure 24 h, contrôle du solde à la minute, heure future refusée (M13) | Tests moteur (ordre intra-journée, heure future, annulation), base (saisie, défaut, migration v1 → v2 réelle sur fichier), sauvegarde v1, parcours Versement complet |
| Libellés de dates confus | Nouveau vocabulaire + ligne d'explication sous chaque date (M15) | Rendus 06c, 07, 11, 11b, 13 relus |

## Itération 1.1.0 — barre A et mise à jour intégrée (7 décembre 2026)
| Exigence | Vérification |
|---|---|
| Barre « capsule » (A) : libellé en ligne à 412 dp, empilé à 320 dp, ×1,3 max, ≥ 48 dp, sémantique, animations réduites, sombre | `capsule_nav_test.dart` (6) ; T37/T38 sans débordement (320 dp, ×1,5, ×2) ; rendus 05, 14, 20, 30 relus |
| Vérification à chaque ouverture, 15 min min., désactivable, échec silencieux, erreur explicite en manuel | `update_test.dart` (contrôleur) |
| Client réseau réel : redirections contrôlées, hôte non autorisé refusé, manifeste trop gros/illisible, hors connexion | `update_test.dart` contre un serveur HTTP local |
| Téléchargement : progression, taille, SHA-256, annulation, aucun fichier partiel laissé, pas de second téléchargement | idem |
| Refus si signataire ou paquet différent ; autorisation d'installation expliquée ; installateur système appelé | contrôleur + `update_flow_test.dart` (4 parcours d'écran) |
| Variante play sans INTERNET ni REQUEST_INSTALL_PACKAGES | test des manifestes + contrôle `aapt` en CI |
| 4 APK signés avec la clé de publication, versionCode 3 identique | `tool/publish_release.sh` (apksigner + aapt) |
| **Non vérifié** : installation réelle d'une mise à jour sur téléphone (pas d'émulateur) | à observer au passage 1.1.0 → 1.1.1 |

## Suivi CI
Chaîne GitHub (7/12/2026) : actions épinglées par SHA complet et passées sur Node 24 (checkout v7.0.1, setup-java v6.3.0, upload-artifact v7.0.2, flutter-action v2.23.0 qui utilise cache v5) ; avertissements Node 20 et setup-java v4 levés ; `main` protégée (PR + CI `build`) ; Dependabot propose chaque mois les mises à jour des actions.

## À faire sur appareil (bloquant avant publication)
1. Installer l'APK sur Android 7 (API 24), Android 13/14+, dernière version ; un entrée de gamme et un grand écran.
2. Mode avion dès l'installation : création, versement, simulation, export, sauvegarde.
3. Retour : navigation à 3 boutons et gestuelle, geste prédictif annulé/validé, clavier ouvert — en particulier Projet → Versement → retour = Projet (correctif 1.0.1, vérifié en test uniquement).
4. Rappels : refus/acceptation de la permission, redémarrage, changement d'heure/fuseau, économie de batterie, contenu sur écran verrouillé.
5. Sons : volume, mode silencieux, Ne pas déranger ; vibrations.
6. Verrou : biométrie, inactivité, aperçu des tâches masqué.
7. TalkBack sur les parcours principaux ; taille de police système maximale.
8. Performance en mode profile (`flutter run --profile`) : démarrage à froid, 60 FPS sur listes et graphiques, mémoire après navigation répétée — **aucune mesure n'a été faite**, aucune promesse de performance.
9. Captures Android réelles pour la fiche Play.

## Limites connues
- Base locale chiffrée depuis la 1.5.0 (S7) : la migration d'une base existante est testée sur fichiers réels (tests `test/db/encrypted_database_test.dart`) mais reste à vérifier sur téléphone (mise à jour depuis la 1.4.0 avec des données, puis Profil → Sécurité).
- Rendus de référence ≠ captures d'appareil ; légère différence possible de rendu des polices.
- Pas de tests d'intégration sur appareil (`integration_test` non exécutable sans émulateur) ; les parcours sont couverts par des tests de widgets sur l'application complète.
- P1 (budget, plans progressifs/saisonniers, rapports étendus) livré en 1.2.0, 1.3.0 et 1.4.0.
