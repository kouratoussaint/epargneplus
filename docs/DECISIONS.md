# Décisions et hypothèses

Légende : 🔒 confidentialité · 💶 coûts · 📦 publication — à valider explicitement par le porteur du projet.

## Chaîne technique
| # | Décision | Raison |
|---|---|---|
| D1 | Flutter 3.50.2 stable, Dart 3.14.2, épinglés (pubspec.lock versionné) | Version stable la plus récente au démarrage (5 déc. 2026). |
| D2 | `material_ui` au lieu de `package:flutter/material.dart` | Material est sorti du framework (déprécié depuis 3.47). |
| D3 | Riverpod 3, GoRouter 18 (`StatefulShellRoute` + pile à fondu), Drift 2.35 + `sqlite3` 3.x (hooks natifs) | Stack de la spécification ; `sqlite3_flutter_libs` est en fin de vie. |
| D4 | compileSdk 37, targetSdk 36, minSdk 24 | `flutter_local_notifications` 23 exige compileSdk 37 ; target 36 conforme aux exigences Play actuelles (à revérifier à la publication 📦). |
| D5 | Calculs en `int` (64 bits) avec bornes contrôlées (1 000 000 000 000 unités, 3 660 échéances) ; BigInt pour les pourcentages et le capital | Les produits N×P restent < 2⁵³ dans les bornes ; erreurs typées au-delà, jamais de troncature. |
| D6 | Pas d'API IA, pas de serveur, pas de Firebase/Supabase | Spécification ; aucun coût d'API 💶. |

## Règles métier
| # | Décision |
|---|---|
| M1 | Une échéance du jour d'une opération est réputée couverte par l'opération ; le réajustement ne porte que sur les échéances **strictement postérieures** à la date du jour. |
| M2 | Annulation = opération `reversal` à la **même date effective** que l'opération d'origine (elle neutralise l'historique), horodatée au moment de l'annulation ; pas de double annulation ni d'annulation d'annulation. |
| M3 | Contrôle de solde **en fin de journée** (une journée ne peut pas finir négative), à toutes les dates de l'historique. |
| M4 | Affectation FIFO des montants déclarés aux échéances = **projection dérivée** (table `allocations` non stockée), base = net au moment de la version du plan. |
| M5 | « À revoir » = projet actif avec échéance passée non couverte ou date de fin dépassée ; dérivé, jamais stocké. |
| M6 | Paliers 25/50/75/100 % sur seuil exact (sans arrondi favorable) ; ceux déjà franchis à la création sont marqués sans célébration ; un seul palier (le plus haut) célébré par opération ; jamais de nouvelle célébration après retrait/re-versement. |
| M7 | Accueil : ensemble = projets **non archivés** ; total, progression globale et compte portent sur ce même ensemble et sont libellés. Filtre « Tous » de la liste = hors archives (les archives ont leur filtre). |
| M8 | Progression affichée arrondie ; jamais « 100 % » avant que la cible soit atteinte. |
| M9 | Désarchivage → « atteint » si net ≥ cible, sinon « actif ». Reprise après pause : réajustement proposé (conserver date/montant/personnaliser) ou reprise sans changement, au choix. |
| M10 | Mode « Épargne libre » à la création : version de plan sans échéance, aucun rappel. |
| M11 | Simulation → projet : la date de départ est conservée si elle est passée (≤ 1 an) ; si elle est future, le projet est créé aujourd'hui et les échéances suivent la date simulée. |
| M12 | Mode capital : aucun champ de rendement (maquette 10 corrigée) ; P = 0 admis en simulation seulement. |
| M13 | **Heure des opérations** (demande du porteur) : chaque versement, retrait et annulation porte une heure locale HH:MM (colonne `effective_time`, schéma v2). L'ordre du registre est date → heure → (annulation après l'opération annulée) → saisie. Un retrait est refusé s'il rend le solde négatif **à n'importe quel instant** (contrôle chronologique, plus seulement en fin de journée). L'heure ne peut pas dépasser l'heure actuelle le jour même. Migration v1 → v2 : l'heure de saisie est reprise pour les opérations saisies le jour même, `00:00` pour les opérations rétrodatées (heure inconnue). Sauvegardes v1 acceptées (heure `00:00`). |
| M14 | **Dates affichées au format JJ/MM/AAAA** partout (écrans, notifications, PDF, CSV), heure en `HH:MM` 24 h. Seuls les titres de mois du calendrier gardent le nom du mois (« Avril 2027 »), l'axe des graphiques affiche `MM/AAAA`. Le **CSV** passe de dates ISO à `JJ/MM/AAAA` + colonne `heure` (choix du porteur, prime sur la spécification qui prévoyait l'ISO) : un tableur français l'interprète directement comme une date. |
| M15 | **Vocabulaire des dates** (les termes « échéance souhaitée », « première échéance » et « date de départ » prêtaient à confusion) : « Je commence à épargner le » (début de l'épargne), « 1er versement prévu le », « Je veux atteindre mon objectif le » (date objectif), « J'épargne jusqu'au » (simulation capital) ; dans le projet « Fin prévue » / « Fin initiale », « Calendrier des versements », « Versement prévu n°N ». Chaque date du formulaire porte une ligne d'explication. Le mot « échéance » n'apparaît plus dans l'interface. |

## Interface et marque
| # | Décision |
|---|---|
| U1 | Logo : master copié octet pour octet dans `brand/master/` (test SHA-256). Dérivés par script (`tool/logo_derive.py`) : seules les composantes connexes **touchant le bord** (ornements d'angle) et leur halo quasi blanc sont remplacées par du blanc ; contrôle automatique que tout autre pixel est identique au master. Redimensionnements proportionnels uniquement. |
| U2 | En-tête compact : **mot-symbole recadré** depuis le master (sans slogan, sans pictogramme), extrait par composantes connexes — **à valider** (spécification 03). Logo complet au splash, à l'onboarding, dans « À propos » et le PDF. Pas de recomposition horizontale pictogramme + texte des maquettes. |
| U3 | Mode sombre : logo sur cartouche blanc, jamais recoloré (test widget). |
| U4 | Icône launcher : pictogramme seul extrait du master, fond blanc, adaptatif (zone de sécurité 66 dp vérifiée cercle + squircle). Pas d'icône monochrome « thémée » Android 13 (elle supposerait une recoloration du logo). Petite icône de notification = pictogramme générique « cible » blanc (exigence Android), pas le logo. |
| U5 | Illustrations : SVG **originaux** dans la palette (aucun découpage des maquettes ni des planches) ; pas de personnages. |
| U6 | Bordure des champs `fieldOutline` (#718096, ≥ 3:1) ajoutée aux tokens ; `outline` (#CBD5E1) réservé aux séparateurs. Barre de progression citron avec liseré foncé + valeur textuelle (contraste composant). |
| U8 | **Transitions de page Android : « fade forwards »** au lieu de la transition prédictive. Avec les onglets à navigateurs imbriqués, la transition prédictive de Flutter laissait l'écran du dessus de **chaque** navigateur s'abonner au geste retour : un seul geste pouvait dépiler plusieurs écrans (ex. Versement → Accueil au lieu du projet). Le geste retour système reste pris en charge ; seule l'animation d'aperçu n'est plus affichée. Couvert par 35 tests de parcours (bouton et geste prédictif). |
| U9 | **Barre de navigation « capsule flottante »** (proposition A retenue par le porteur) : capsule blanche (surface en sombre) à marges, pastille dégradée marine → bleu sur l'onglet actif, libellé à côté de l'icône avec point citron quand la largeur le permet (mesure réelle du texte), sinon icône au-dessus du libellé ; libellés toujours visibles, mise à l'échelle limitée à ×1,3 dans la barre (nom complet annoncé par TalkBack et l'infobulle), zones ≥ 48 dp, animation des largeurs coupée si les animations sont réduites. Le contenu ne défile pas sous la capsule (pas d'`extendBody`) pour ne masquer aucun bouton. |
| U7 | Navigation basse masquée sur les formulaires plein écran (nouveau projet, versement/retrait, réajustement) ; conservée ailleurs. Pas de menu hamburger. |

## Sécurité et confidentialité
| # | Décision |
|---|---|
| S1 🔒 | ~~Base SQLite non chiffrée au repos dans le MVP~~ — remplacée par S7 à partir de la 1.5.0. Restent : sandbox, `allowBackup=false`, règles d'extraction excluant tous les domaines, verrou d'interface, FLAG_SECURE optionnel (activé par défaut). |
| S2 🔒 | PIN 4–8 chiffres, PBKDF2-HMAC-SHA256 120 000 itérations, sel 16 octets, en isolat ; comparaison à temps constant ; 5 essais puis attente 30 s doublée jusqu'à 15 min, compteur dans le Keystore. « Code oublié » = effacement explicite (saisie « EFFACER ») puis restauration éventuelle d'une sauvegarde — aucun contournement. |
| S3 🔒 | Sauvegarde : AES-256-GCM (bibliothèque `cryptography`), clé PBKDF2-HMAC-SHA256 210 000 itérations, en-tête authentifié (AAD), SHA-256 du contenu en clair, mot de passe ≥ 8 caractères, taille ≤ 25 Mo. Restauration : en-tête → mot de passe → somme → schéma → FK → cohérence du registre → aperçu → copie `VACUUM INTO` → remplacement transactionnel. |
| S4 🔒 | Notifications : sans montant par défaut, `visibility=private`, catégorie rappel, canal dédié. |
| S5 🔒 | Pas d'INTERNET en release (`tools:node="remove"`), pas d'alarme exacte, `POST_NOTIFICATIONS` demandée à l'activation d'un rappel. |
| S6 🔒 | Prénom et préférences non sensibles dans `shared_preferences` ; aucun secret hors Keystore. |
| S7 🔒 | **Base chiffrée au repos** (1.5.0, choix du porteur le 7/12/2026) : SQLite3MultipleCiphers 2.7.1 via le hook `sqlite3` (`source: sqlite3mc`, licence MIT, SQLite récent, sans OpenSSL) plutôt que SQLCipher (SQLite plus ancien, OpenSSL lié). Chiffrement ChaCha20-Poly1305 par défaut ; clé aléatoire 256 bits (`Random.secure`) dans le Keystore (`flutter_secure_storage`, nom `db.key.v1`), jamais affichée ni exportée ; `PRAGMA hexkey` puis contrôle `sqlite3mc_version()` à chaque connexion (pas de repli silencieux en clair). Migration des bases en clair sur copie vérifiée puis renommage atomique ; échec = base d'origine intacte, nouvel essai au démarrage suivant, état affiché dans Sécurité. Clé perdue = écran dédié et effacement explicite « EFFACER » ; bibliothèque absente = aucun effacement proposé. Conséquence : changer de téléphone passe par une sauvegarde exportée. Coût mesuré : +0,28 Mo par architecture (libsqlite3mc.so 2,0 Mo contre 1,7 Mo). |

## Lot P1 — budget
| # | Décision |
|---|---|
| B1 | Budget **mensuel** déclaré volontairement : montant direct ou revenus − dépenses essentielles (jamais négatif, revenus jamais considérés comme garantis). Une part est une intention : aucun versement n'est créé, aucun argent n'est déplacé ; « Verser » ouvre un versement prérempli que l'utilisateur confirme. |
| B2 | Répartition proposée (moteur pur `BudgetPlanner`) : 1) reste prévu d'ici la fin du mois (retards compris) par priorité décroissante puis prochain versement le plus proche ; 2) surplus au prorata des poids de priorité (haute 3, normale 2, faible 1) par pas de 100 unités mineures, plafonné au reste à épargner ; reliquat < pas non réparti. Déterministe ; total <= disponible et part <= reste vérifiés (2 000 cas aléatoires). |
| B3 | Projets concernés : actifs et non atteints. Projets en pause, archivés ou atteints exclus de la proposition ; leurs parts déjà enregistrées restent visibles. |
| B4 | « Versé ce mois » = solde de fin de mois − solde de fin du mois précédent (versements − retraits, annulations comprises), plafonné à la part pour le suivi. |
| B5 | Schéma v3 : `budgets` (clé mois AAAA-MM) et `budget_allocations` (clé mois + projet, suppression en cascade avec le projet) ; sauvegarde v3, anciennes charges utiles complétées par des listes vides. |

## Lot P1 — rythmes de versements
| # | Décision |
|---|---|
| R1 | Progressif et saisonnier s'appliquent à « Fixer une date » (le moteur répartit le reste à épargner sur les versements selon des poids) ; « selon mes revenus » s'applique à « Fixer un montant » (montant = part des revenus déclarés du mois, la date en découle). Mode capital : régulier uniquement. |
| R2 | Répartition pondérée exacte : méthode du plus fort reste par pas de 100 unités mineures, reliquat sur le dernier versement de poids non nul ; mois de pause = aucun versement prévu. Les coefficients saisonniers sont donc respectés à 100 FCFA près. |
| R3 | Progressif : poids entiers (BigInt) w(k+1) = w(k) + w(k)·pas, calcul linéaire ; hausse limitée à 20 % par versement ; un réajustement reprend la progression au rang atteint (décalage enregistré). |
| R4 | Revenus : saisis volontairement, jamais considérés comme garantis (mention dans l'aperçu et les hypothèses) ; tous nuls = refus explicite. |
| R5 | Schéma v4 : colonne `rhythm` (JSON) dans `plan_versions` ; absence = régulier, donc les plans existants ne changent pas. |

## Lot P1 — rapports étendus
| # | Décision |
|---|---|
| E1 | Périodes calendaires : mois, trimestre, année ; aucune donnée nouvelle n'est stockée, tout est recalculé à partir du journal et des versions de plan. |
| E2 | Prévu d'une période = échéances dont la date tombe dans la période, chacune lue dans la version du plan en vigueur à cette date (une échéance postérieure au réajustement suivant est ignorée). Le passé n'est donc pas réécrit. |
| E3 | Réalisé = épargne nette déclarée (versements − retraits, annulations classées selon l'opération annulée) ; l'épargne initiale d'un projet commencé dans la période est montrée à part et n'entre pas dans le taux de réalisation. |
| E4 | Totaux dans la devise d'affichage ; projets dans une autre devise exclus et signalés. Projets commencés après la période exclus. |
| E5 | Export PDF : même règle que les autres exports 🔒 (confirmation, partage manuel, fichier temporaire supprimé, aucun envoi automatique). |

## Mise à jour intégrée 🔒 📦
| # | Décision |
|---|---|
| P1 | Demande du porteur : mise à jour intégrée et lien GitHub direct de l'APK à chaque version. Distribution des APK par les **Releases GitHub** du dépôt public (les APK y sont publics). |
| P2 | **Deux variantes** : `github` (mise à jour intégrée, permissions INTERNET et REQUEST_INSTALL_PACKAGES) et `play` (aucune des deux, vérifié en CI). Le règlement Google Play interdit qu'une application se mette à jour hors du Store et réserve REQUEST_INSTALL_PACKAGES à d'autres usages. |
| P3 | 🔒 Premier accès réseau de l'application : **vérification à chaque ouverture** (choix du porteur), au plus toutes les 15 minutes, désactivable ; GET anonyme du manifeste public `update.json`, HTTPS et hôtes GitHub uniquement (redirections contrôlées), aucune donnée personnelle ; GitHub voit l'adresse IP (indiqué dans Confidentialité). Échec silencieux hors connexion. Téléchargement uniquement sur accord. |
| P4 | 🔒 Intégrité : taille et SHA-256 du manifeste, paquet, versionCode et **certificat signataire identique** à l'application installée, avant de confier l'APK à l'installateur Android (confirmation système obligatoire, aucune installation silencieuse). FileProvider limité au dossier `cache/updates`. |
| P5 | 🔒 **Clé de publication dédiée** créée par Claude à la demande du porteur (RSA 4096, jusqu'en 2056), hors dépôt ; copie remise au porteur. Le proxy de l'environnement interdisant l'écriture des secrets GitHub Actions, la 1.1.0 est signée et publiée depuis l'environnement de développement ; le workflow `Publication` prendra le relais dès que le porteur aura ajouté les secrets. |
| P6 | APK par architecture construits séparément (`--target-platform`) : `--split-per-abi` multiplie le versionCode (ex. 2003) et casserait l'ordre des mises à jour. Publiés : arm64-v8a, armeabi-v7a, x86_64, universel. |
| P7 | Les APK 1.0.x de test étaient signés avec une clé de debug : passage à la 1.1.0 = sauvegarde, désinstallation, installation, restauration (une seule fois). |

## Publication 📦 💶
- Identifiant Android retenu : `com.fasosoft.epargneplus`. Nom commercial « Épargne+ » à vérifier ; frais de compte Play Console (paiement unique) à la charge du porteur.
- Dépôt GitHub : `kouratoussaint/epargneplus` (public). Branche `main` à protéger (revue obligatoire, CI requise) ; travail sur `feature/*` via PR.
- Aucun AAB signé : aucune clé de publication fournie.
