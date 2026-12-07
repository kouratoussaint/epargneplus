# Matrice exigences P0 → implémentation → tests

| Exigence | Implémentation | Tests |
|---|---|---|
| F01 Splash : logo exact, init locale, pas de délai forcé, verrou | `onboarding/presentation/splash_screen.dart`, garde du routeur | T36 (garde), test SHA-256 du master |
| F02 Onboarding 3 pages, Passer/Retour/Suivant/Commencer, revoir depuis l'aide | `onboarding_screen.dart`, `/onboarding?replay=1` | Parcours complet, rendus 02–04 |
| F03 Configuration facultative (prénom, devise, préférences, rappel opt-in) | `setup_screen.dart` | Parcours complet |
| F04 Accueil : total déclaré, masquage, actifs, actions rapides, prochain versement, progression globale, état vide | `home/presentation/home_screen.dart` | T18 (widget), état vide, T29, T37 |
| F05 Projets : liste, recherche, filtres, tri, ajout | `projects_screen.dart` (`filterAndSort`) | T21, T38 |
| F06 Nouveau projet (catégorie, priorité, mode, cible, initiale, départ, fréquence, échéance) | `project_form_screen.dart` (2 étapes, aperçu moteur, brouillon) | T23, rendus 06b/06c |
| F07 Simuler sans écrire | `simulate_screen.dart`, `SimulationSession` (état local) | Parcours complet (« la simulation ne crée rien ») |
| F08 Formulaires : épargne initiale dans les 3 modes, dates explicites, validation immédiate | `simulation_form_screen.dart` | T03 via l'interface, rendus 09/10 |
| F09 Résultats : hypothèses, courbe, échéancier, modifier, comparer, créer | `simulation_result_screen.dart` | Parcours complet, rendu 11 |
| F10 Validation : nom, catégorie, rappel, résumé, enregistrement unique | `simulation_save_screen.dart` (identifiant généré à l'ouverture) | Création idempotente, parcours complet |
| F11 Détail : cible, net, reste, échéances prévue/initiale, statut, progression, calendrier, opérations, modifier | `project_detail_screen.dart`, `schedule_screen.dart` | T22, pause/archivage, T38 |
| F12 Versement/retrait : montant, date, note, confirmation, aucun paiement | `ledger/presentation/operation_screen.dart` | T12–T14, T31, parcours complet |
| F13 Réajustement : 3 politiques, aperçu ancien/nouveau, confirmation, versions | `replan_screen.dart`, `core/engine/replan.dart` | T11, T17, parcours complet |
| F14 Suivi : réel/prévision, répartition, échéances, historique filtrable, export | `tracking_screen.dart`, `export_service.dart` | Exports CSV/PDF, T16 (moteur) |
| F15 Notifications : liste lus/non lus, accès projet, paramètres, discret | `notifications_screen.dart`, `inbox_repository.dart`, `reminder_planner.dart` | T32, T33 |
| F16 Profil : nom, devise, thème, animations, sons, vibrations, sécurité, données, aide, confidentialité, à propos | `settings/presentation/*` | T29, T30, T36 |
| F17 États : vide, validation, erreur locale, confirmation, atteint, pause, archivage, restauration | composants `EmptyState`, `InlineMessage`, `confirmDialog`, `celebration.dart` | T15, T31, T35 |
| Règles projet (nom 1–80, note ≤ 500, devise immuable, statuts, suppression explicite) | `project_repository.dart`, contraintes SQL | validation, devise immuable, suppression définitive |
| Transactions (pas de futur, solde ≥ 0 à toute date, annulation tracée, FIFO, retard par montant) | `core/engine/ledger.dart`, `metrics.dart` | T13, T14, FIFO, propriété « solde jamais négatif » |
| Moteur (unités mineures, bornes, calendrier civil, 3 modes, réajustement, indicateurs) | `core/engine/*` | T01–T11, T16, T18, 5 tests de propriétés (≈ 4 800 cas) |
| Retour Android (ordre de traitement, double appui 2 s, PopScope, prédictif) | `app/back_handling.dart`, `app/shell.dart`, `DirtyFormScope` | T21–T28 |
| Animations / réduction / performances | `MotionPolicy`, `FadeIndexedStack`, thème sans transitions | T29 |
| Sons et vibrations (désactivés par défaut, anti-rebond, après commit) | `core/feedback/feedback_service.dart`, 10 OGG originaux | T30, T31 |
| Sécurité (PIN dérivé, essais, biométrie, inactivité, FLAG_SECURE, sauvegardes exclues) | `core/security/lock_service.dart`, `MainActivity.kt`, manifeste | T36 |
| Sauvegarde / restauration chiffrées | `core/backup/*`, `backup_screen.dart` | T34, T35 |
| Exports CSV (anti-injection) / PDF (réel ≠ prévision, daté) | `tracking/data/export_service.dart` | Exports |
| Hors ligne, aucune télémétrie | aucune dépendance réseau ; INTERNET retirée en release | T19 |
| Accessibilité (≥ 48 dp, sémantique, texte agrandi, couleur jamais seule) | composants du design system | T37, T38, T39 |
| Marque (master intact, dérivés, sombre sur cartouche, icône adaptative) | `brand/`, `tool/logo_derive.py`, `AppLogo` | SHA-256, T39 |
| Données fictives absentes de la production | aucune donnée de démonstration dans `lib/` ; jeux fictifs uniquement dans `test/` | T18 (« aucune valeur fictive de maquette ») |
