# language: fr

Fonctionnalité: Consultation d’une demande au registre wallet à vérifier
  Le vérificateur lit tout le dossier et son historique avant de contrôler l’identité.

  Contexte:
    Sachant que l’organisation "LOCAVÉLO" a soumis une demande au registre wallet le "12/10/2026"

  Scénario: Le vérificateur ouvre une demande depuis son tableau de bord
    Sachant que je suis un vérificateur du registre wallet
    Et que je me connecte
    Quand je me rends sur le chemin "/verification/registre-wallet"
    Et que je consulte la demande au registre de "LOCAVÉLO" depuis la liste
    Alors l’en-tête de la demande a pour sous-titre "LOCAVÉLO"
    Et l’en-tête de la demande contient "En cours de vérification"
    Et le titre de la page contient "Vérification de la demande"
    Et le titre de la page contient "LOCAVÉLO"
    Et les onglets de la demande sont "Demande, Vérification, Historique"
    Et l’onglet sélectionné est "Demande"

  Scénario: Le vérificateur lit le dossier sans pouvoir le modifier
    Sachant que je suis un vérificateur du registre wallet
    Et que je me connecte
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Alors le dossier présente tous les blocs d’une demande au registre
    Et le dossier ne propose aucune saisie ni modification

  Scénario: Le dossier se termine par les conditions acceptées par le demandeur
    Sachant que je suis un vérificateur du registre wallet
    Et que je me connecte
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Alors le dossier se termine par les conditions acceptées :
      | J’ai pris connaissance de la politique d’enregistrement et des conditions d’utilisation du registre, et je les valide. |
      | Je certifie que ces informations sont exactes et je m’engage à les tenir à jour.                                      |
    Et la case de la politique d’enregistrement renvoie vers la politique publiée, dans une nouvelle fenêtre

  Scénario: Un vérificateur qui est aussi le demandeur reste en lecture seule
    Sachant que je suis un vérificateur du registre wallet
    Et que la demande au registre de "LOCAVÉLO" est la mienne et attend mes modifications
    Et que je me connecte
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Alors le dossier ne propose aucune saisie ni modification

  Scénario: Aucune messagerie n’est proposée
    Sachant que je suis un vérificateur du registre wallet
    Et que je me connecte
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Alors la page ne contient pas de lien "Messagerie"
    Et la page ne contient pas "message"

  Scénario: L’historique liste les événements du plus récent au plus ancien, avec leur auteur et leur heure
    Sachant que la demande au registre de "LOCAVÉLO" a connu les événements suivants :
      | Événement       | Auteur         | Date             |
      | approve         | Victor Hugo    | 15/10/2026 16:45 |
      | submit          | Camille Martin | 12/10/2026 10:00 |
      | request_changes | Victor Hugo    | 13/10/2026 09:30 |
    Et que je suis un vérificateur du registre wallet
    Et que je me connecte
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Alors l’historique de la demande s’intitule "Derniers événements liés à cette demande"
    Et l’historique de la demande montre, dans cet ordre :
      | Auteur         | Date               |
      | HUGO Victor    | 15/10/2026 à 16:45 |
      | HUGO Victor    | 13/10/2026 à 09:30 |
      | MARTIN Camille | 12/10/2026 à 10:00 |
    Et l’historique de la demande ne propose aucun lien vers une habilitation

  @javascript
  Scénario: Les flèches du clavier affichent le contenu de l’onglet sélectionné
    Sachant que la demande au registre de "LOCAVÉLO" a connu les événements suivants :
      | Événement | Auteur         | Date             |
      | submit    | Camille Martin | 12/10/2026 10:00 |
    Et que je suis un vérificateur du registre wallet
    Et que je me connecte
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Et que j’ouvre l’onglet « Vérification »
    Et que j’appuie sur la flèche droite depuis l’onglet "Vérification"
    Alors l’onglet sélectionné est "Historique"
    Et le panneau affiché contient "a soumis la demande"

  Scénario: Un justificatif signalé comme malveillant ne se télécharge pas
    Sachant que le justificatif du nom de la demande au registre de "LOCAVÉLO" est signalé comme malveillant
    Et que je suis un vérificateur du registre wallet
    Et que je me connecte
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Alors il y a un badge "Ce fichier contient un virus"
    Et le lien de téléchargement de pièce jointe est désactivé

  Scénario: Un instructeur sans le rôle de vérificateur n’ouvre pas une demande
    Sachant que je suis un instructeur "API Entreprise"
    Et que je me connecte
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Alors il y a un message d'erreur contenant "Vous n'avez pas le droit d'accéder à cette page"
    Et la page ne contient pas "LOCAVÉLO"

  Scénario: Un manager de tous les services DINUM n’ouvre pas une demande
    Sachant que je suis un manager de tout "dinum"
    Et que je me connecte
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Alors il y a un message d'erreur contenant "Vous n'avez pas le droit d'accéder à cette page"
    Et la page ne contient pas "LOCAVÉLO"

  Scénario: Un brouillon jamais soumis reste inaccessible
    Sachant que l’organisation "BROUILLON SAS" a une demande au registre wallet jamais soumise
    Et que je suis un vérificateur du registre wallet
    Et que je me connecte
    Alors la consultation de la demande au registre de "BROUILLON SAS" est introuvable
