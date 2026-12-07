# Changelog

## [1.0.0] — 2026-12-07 (non publié)
### Ajouté
- Moteur de calcul pur : calendrier civil (ancrage mensuel, bornes), simulateurs montant / durée / capital sans rendement,
  réajustement (conserver date / montant / personnaliser), registre avec annulations, affectation FIFO, indicateurs,
  totaux par devise, paliers de célébration.
- Persistance Drift/SQLite : schéma v1, contraintes, idempotence des opérations, transactions atomiques, versions de plan.
- Interface Material 3 selon la direction artistique : accueil, projets, création en 2 étapes, détail, versement/retrait,
  réajustement, échéancier, simulateur complet, suivi (courbes réel/prévision, calendrier, historique), notifications,
  profil, sécurité, données, aide/confidentialité/à propos ; thèmes clair et sombre.
- Retour Android : double appui sur l'accueil, retour vers l'accueil depuis les autres onglets, formulaires protégés,
  modales, geste prédictif.
- Rappels locaux discrets (alarmes inexactes, reprogrammation au démarrage, boîte de réception).
- Verrou PIN/biométrie, masquage dans l'aperçu des tâches, sauvegarde chiffrée et restauration vérifiée, exports CSV/PDF.
- Sons originaux (désactivés par défaut), vibrations, réduction des animations, mode performances.
- 102 tests automatisés, rendus de référence, CI GitHub (non activée).
