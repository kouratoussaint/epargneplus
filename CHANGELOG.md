# Changelog

## [1.5.0] — 2026-12-07
### Sécurité
- Base locale chiffrée (SQLite3MultipleCiphers, ChaCha20-Poly1305), clé aléatoire de 256 bits dans le Keystore
  Android, créée et confirmée avant toute écriture.
- Migration automatique des bases existantes : chiffrement d'une copie, vérification (intégrité, nombre de lignes de
  chaque table), substitution atomique ; en cas d'échec la base d'origine reste intacte et l'opération est retentée.
- Clé introuvable : écran dédié, effacement uniquement après saisie de « EFFACER », puis restauration d'une sauvegarde.
  Bibliothèque de chiffrement non chargée : aucun effacement proposé.
- Profil → Sécurité affiche l'état du chiffrement ; copie de sécurité avant restauration chiffrée elle aussi.
- Licence MIT de SQLite3MultipleCiphers ajoutée aux licences de l'application.
### Corrigé
- « Code oublié » efface aussi les budgets du mois.

### Chaîne de construction
- Actions GitHub épinglées par SHA et passées sur Node 24 (checkout v7, setup-java v6, upload-artifact v7, flutter-action
  v2.23) ; jeton Git non conservé après le clonage ; Dependabot mensuel pour les actions. Aucun changement de l'application.

## [1.4.0] — 2026-12-07
### Ajouté (lot P1)
- Rapports étendus (Suivi → « Rapports détaillés ») : bilan du mois, du trimestre ou de l'année, navigation entre
  périodes ; épargne au début et à la fin, versements, retraits, épargne nette déclarée.
- Prévu et réalisé : versements prévus sur la période, taux de réalisation ; budget réparti des mois concernés.
- Trimestre et année : graphique mois par mois (déclaré / prévu) avec résumé accessible ; détail par projet.
- Export PDF du rapport de la période (confirmation, partage choisi par l'utilisateur, fichier temporaire supprimé).
- Le prévu d'une date passée est lu dans la version du plan en vigueur à cette date (un réajustement ne réécrit pas
  le passé) ; les projets dans une autre devise sont signalés et non additionnés.

## [1.3.0] — 2026-12-07
### Ajouté (lot P1)
- Rythmes de versements : progressif (+2/5/10 % par versement), saisonnier (mois forts ×1,5/2/3, mois creux moitié ou
  pause), selon les revenus déclarés (10 à 50 %, revenu habituel ou mois par mois). Formulaire de projet et simulateur.
- Moteur : répartition pondérée exacte (plus fort reste, pas de 100), poids progressifs en calcul linéaire (BigInt),
  rythme conservé et décalé lors des réajustements ; « Conserver le montant » masqué pour les rythmes pondérés.
- Aperçu : fourchette des montants et mini-histogramme ; rythme affiché sur l'écran du projet et dans les résultats.
- Base en schéma v4 (colonne `rhythm` des versions de plan, migration sans perte) ; sauvegardes v4.

## [1.2.0] — 2026-12-07
### Ajouté (lot P1)
- Budget du mois : disponible déclaré (direct ou revenus − dépenses essentielles), répartition manuelle ou proposée
  selon les priorités (versements prévus d'ici la fin du mois d'abord, puis surplus au prorata des priorités par pas
  de 100), confirmation obligatoire, contrôle total <= disponible et part <= reste à épargner.
- Écran Budget du mois (navigation par mois, suivi versé / réparti, « Verser » prérempli), carte sur l'Accueil.
- Base en schéma v3 (tables budgets, budget_allocations ; migration sans perte) ; sauvegardes v3 (anciennes acceptées).

## [1.1.1] — 2026-12-07
### Corrigé
- « Je commence à épargner le » : date future acceptée (jusqu'à 10 ans), comme dans le simulateur.
- Projet pas encore commencé : message sur l'écran du projet, versement et retrait désactivés jusqu'au début,
  écran d'opération protégé (plus de sélecteur de date impossible), prévision du graphique à partir du début.
- Simulation enregistrée : la date de début simulée est conservée (elle était ramenée à aujourd'hui).

## [1.1.0] — 2026-12-07
### Ajouté
- Barre de navigation « capsule flottante » (proposition A) : pastille active élargie, libellé en ligne ou empilé selon la
  place, mode sombre, animations réduites respectées, accessibilité (rôle, état, position).
- Mise à jour intégrée (variante APK direct) : vérification à chaque ouverture (désactivable), bannière d'accueil,
  écran Profil > Mises à jour, téléchargement de l'APK adapté au téléphone avec progression et annulation, contrôles
  taille / SHA-256 / paquet / version / signature, installation par Android, aide à l'autorisation d'installation.
- Variantes Android `github` et `play` (la variante Play reste sans Internet) ; publication sur GitHub Releases
  (script `tool/publish_release.sh`, workflow `Publication`, `update.json`, `SHA256SUMS.txt`).
### Modifié
- Première version signée avec la clé de publication dédiée.
- Confidentialité : explication de la vérification des mises à jour.

## [1.0.1] — 2026-12-07 (non publié)
### Corrigé
- Retour Android : un retour depuis Versement/Retrait, Réajuster, Modifier, Simuler ou Nouveau projet revient
  désormais à l'écran d'origine (ex. le projet) et non à l'accueil, avec le bouton comme avec le geste prédictif.
  L'étape 2 de « Nouveau projet » revient à l'étape 1.
### Modifié
- Dates au format JJ/MM/AAAA dans toute l'application, les notifications et les exports PDF/CSV.
- Chaque opération est datée **avec heure** (champ Heure, 24 h) ; historique classé à la minute ; annulations
  affichées avec leur heure de saisie. Base en schéma v2 (migration automatique sans perte) ; anciennes sauvegardes acceptées.
- Libellés de dates clarifiés : « Je commence à épargner le », « 1er versement prévu le », « Je veux atteindre mon
  objectif le », « Fin prévue », « Calendrier des versements », avec une ligne d'explication sous chaque date.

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
