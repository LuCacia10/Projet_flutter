RAZANAJAO Rovaniaina Lucacia
139/L2GL
Sujet : 4. Application mobile de prise de rendez-vous dans une administration

Documentation de l’Application
Guichet Citoyen & Prise de Rendez-vous

1. Présentation et Objectifs du Projet
L’application est une solution complète de gestion des rendez-vous et des files d’attente pour les services publics (Mairies, Préfectures, Guichets administratifs, Postes, etc.).

Elle résout deux problèmes majeurs :

Pour les citoyens / usagers : Éliminer les longues files d’attente physiques grâce à la réservation de créneaux en ligne et la délivrance instantanée d’un ticket numérique muni d’un QR Code.

Pour les agents administratifs : Fournir un tableau de bord de régulation pour appeler les citoyens par leur numéro de ticket et fluidifier le passage aux guichets.

2. Les 2 Modes Principaux (Double Interface)
Dans la barre supérieure sombre, un sélecteur permet de basculer instantanément entre les deux vues :

A. Le Mode "App Usager" (Interface Mobile Citoyenne)
Présenté sous la forme d’un cadre smartphone moderne avec Dynamic Island (ou en mode plein écran via le bouton dédié). Il comprend 3 onglets et un bouton d’action rapide :

Onglet "Services" (Catalogue des démarches) :

Présentation des démarches administratives officielles :

Passeport biométrique (durée : 20 min, Guichet 01)

Carte Nationale d’Identité (CNI) (durée : 15 min, Guichet 02)

Actes d’État Civil & Mariage (durée : 15 min, Guichet 03)

Permis de conduire & Cartes grises (durée : 25 min, Guichet 04)

Fonctionnalités associées :

Bannière d’accueil avec indicateur de créneaux ouverts et bouton d’action rapide.

Informations sur les durées estimées et les pièces justificatives requises.

Bouton Central Flottant [+ Nouveau RDV] :

Déclenche le tunnel de réservation multi-étapes :

Étape 1 : Sélection de la démarche administrative dans un menu déroulant.

Étape 2 : Choix du créneau horaire parmi les horaires disponibles (ex : 08:30, 09:15, 10:00, 14:00...).

Étape 3 : Saisie des coordonnées de l’usager (Nom, Prénom, Téléphone) avec pré-remplissage automatique si l’usager est connecté.

Validation : Génération immédiate d’un numéro de ticket officiel unique (ex : T-342, A-104).

Onglet "Mes RDV" (Gestion des réservations & Tickets) :

Liste chronologique des rendez-vous enregistrés.

Badges de statut colorés (Confirmé, En attente, En cours, Terminé).

Détail complet : Lieu/Mairie, Numéro du guichet attribué, Date, Heure, et Nom du titulaire.

Bouton "Afficher le QR Code de passage" :

Ouvre une modale élégante affichant le ticket officiel imprimable avec son QR Code vectoriel scannable pour validation physique à la borne d’accueil.

Onglet "Profil" :

Récapitulatif du profil de l’usager connecté (Nom, Email, Téléphone, Type de compte).

Statut des notifications SMS et rappels de rendez-vous.

B. Le Mode "Guichet Agent" (Tableau de Bord Administratif)
Destiné aux agents d’accueil et conseillers municipaux derrière leurs guichets :

Afficheur Grand Écran du Ticket en cours : Encadré rétroéclairé affichant en gros caractères jaunes le ticket actuellement reçu au guichet (ex : A-104).

File d’attente en temps réel : Liste des citoyens attendus classés par horaire de passage. Affichage du Nom de l’usager, de la démarche demandée et de l’heure exacte.

Bouton [Appeler] (Appel du citoyen) : Met à jour l’afficheur en temps réel et envoie une notification sonore/visuelle de convocation au guichet.

Bouton [Valider le passage] : Marque le rendez-vous comme "Terminé" et fait avancer la file d’attente.

3. Système d’Authentification & Gestion des Rôles
Bouton [Connexion] dans le header :

Ouvre une boîte de dialogue interactive pour se connecter ou s’inscrire.

Choix du rôle : Citoyen / Usager ou Agent Guichet.

Formulaire avec champs interactifs : Nom, Prénom, Email, Numéro de téléphone.

Profil persistant :

Dès la connexion, l’avatar avec les initiales de l’utilisateur apparaît dans le header.

Les formulaires de réservation s’adaptent automatiquement avec ses données personnelles.

Possibilité de se déconnecter en un clic.

4. Centre de Notifications
Situé en haut à droite avec badge de compteur rouge dynamique.

Enregistre l’historique des actions :

Confirmation de réservation d’un nouveau ticket.

Rappel de l’horaire de passage.

Alertes sur l’ouverture de nouveaux créneaux.

5. Architecture Technique & Bonnes Pratiques
Élément	Implémentation
Framework	Flutter 3.x / Dart (compatible Web, Android, iOS, Windows, macOS)
Design System	Material Design 3 personnalisé (Palette Slate #0F172A, Bleu Royal #2563EB, Émeraude #10B981)
Moteur QR Code	Rendu graphique vectoriel natif via CustomPainter (aucun package tiers instable requis)
Responsive Design	Double mode automatique : Cadre Smartphone centré avec barre d’état et mode plein écran
Gestion d’état	StatefulWidget réactif avec mise à jour en temps réel des listes et des compteurs
6. Commandes utiles pour exécuter l’application
Action	Commande Terminal
Lancer dans Google Chrome	flutter run -d chrome
Lancer dans Microsoft Edge	flutter run -d edge
Lancer sur Smartphone Android (USB)	flutter run
Actualiser les modifications (Hot Reload)	Touche r dans le terminal
Recharger complètement (Hot Restart)	Touche R dans le terminal
Arrêter l’application	Touche q ou Ctrl + C
7. Conclusion
L’application Guichet Citoyen & Prise de Rendez-vous est une solution moderne, fluide et sécurisée pour 
la gestion des services publics. Elle améliore significativement l’expérience des usagers tout en 
optimisant le travail des agents administratifs grâce à une interface intuitive et un design adapté aux besoins de chacun.
