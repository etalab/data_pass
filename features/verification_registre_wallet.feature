# language: fr

Fonctionnalité: Accès à la vérification du registre wallet
  Seules les personnes désignées vérifient les demandes d’enregistrement.

  Scénario: Un vérificateur arrive sur « Demandes et enregistrements » à la connexion, seule entrée de son menu
    Sachant que je suis un vérificateur du registre wallet
    Et que je me connecte
    Alors le titre principal de la page contient "Demandes et enregistrements"
    Et la page ne contient pas de lien "Espace instruction"
    Et la page ne contient pas de lien "Toutes mes habilitations"

  Scénario: Un vérificateur qui a ses propres demandes les retrouve depuis le menu
    Sachant que je suis un vérificateur du registre wallet
    Et que j'ai 1 demande d'habilitation "API Entreprise" en brouillon
    Et que je me connecte
    Alors le titre principal de la page contient "Demandes et enregistrements"
    Quand je clique sur "Toutes mes habilitations"
    Alors le titre principal de la page contient "Demandes et habilitations"
    Et la page contient "API Entreprise"

  Scénario: Un vérificateur ouvre la page du registre depuis le menu
    Sachant que je suis un vérificateur du registre wallet
    Et que je me connecte
    Quand je me rends sur le chemin "/compte"
    Quand je clique sur "Demandes et enregistrements"
    Alors le titre principal de la page contient "Demandes et enregistrements"

  Scénario: Un vérificateur qui est aussi instructeur n’a qu’une entrée de menu pour ses deux tableaux de bord
    Sachant que je suis un instructeur "API Entreprise"
    Et que j’ai aussi le rôle de vérificateur du registre wallet
    Et que je me connecte
    Alors la page ne contient pas de lien "Espace instruction"
    Et la page ne contient pas de lien "Toutes mes habilitations"
    Et les onglets du tableau de bord sont "Demandes d’habilitation, Habilitations, Demandes d’enregistrement, Enregistrements"
    Quand je clique sur "Demandes et enregistrements"
    Alors les onglets du tableau de bord sont "Demandes d’habilitation, Habilitations, Demandes d’enregistrement, Enregistrements"

  Scénario: Un instructeur qui n’est pas vérificateur garde ses deux entrées de menu
    Sachant que je suis un instructeur "API Entreprise"
    Et que je me connecte
    Alors la page contient "Toutes mes habilitations"
    Et la page contient "Espace instruction"
    Et la page ne contient pas de lien "Demandes et enregistrements"

  Scénario: Le retrait du rôle prend effet tout de suite
    Sachant que je suis un vérificateur du registre wallet
    Et que je me connecte
    Quand mon rôle de vérificateur est retiré
    Et que je me rends sur le chemin "/verification/registre-wallet"
    Alors je suis sur la page "Demandes et habilitations"
    Et il y a un message d'erreur contenant "Vous n'avez pas le droit d'accéder à cette page"
    Et la page ne contient pas de lien "Demandes et enregistrements"

  Scénario: Un manager de tous les services DINUM n’a pas accès
    Sachant que je suis un manager de tout "dinum"
    Et que je me connecte
    Quand je me rends sur le chemin "/verification/registre-wallet"
    Alors je suis sur la page "Demandes et habilitations"
    Et il y a un message d'erreur contenant "Vous n'avez pas le droit d'accéder à cette page"
    Et la page ne contient pas de lien "Demandes et enregistrements"
