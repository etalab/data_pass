# language: fr

Fonctionnalité: Tableau de bord des demandes au registre wallet à vérifier
  Le vérificateur voit les demandes à vérifier, la plus urgente d’abord, avec le délai restant.

  Contexte:
    Sachant que nous sommes le "20/10/2026"

  Scénario: Les demandes à vérifier sont triées de la plus urgente à la moins urgente
    Sachant que l’organisation "PHARMA’LIEN" a soumis une demande au registre wallet le "19/10/2026"
    Et que l’organisation "LOCAVÉLO" a soumis une demande au registre wallet le "12/10/2026"
    Et que l’organisation "VÉLOCITÉ URBAINE" a soumis une demande au registre wallet le "14/10/2026"
    Et que je suis un vérificateur du registre wallet
    Et que je me connecte
    Quand je me rends sur le chemin "/verification/registre-wallet"
    Alors la liste des demandes à vérifier est, dans cet ordre :
      | Organisation     | Soumise le | Délai restant             |
      | LOCAVÉLO         | 12/10/2026 | Dépassé de 1 jour ouvré   |
      | VÉLOCITÉ URBAINE | 14/10/2026 | 1 jour ouvré restant      |
      | PHARMA’LIEN      | 19/10/2026 | 4 jours ouvrés restants   |
    Et la page contient "3 demandes"
    Et la page contient "En cours de vérification"
    Et la page contient "Délai de 5 jours ouvrés à partir de la soumission, du lundi au vendredi hors jours fériés."
    Et la page ne contient pas "politique d’enregistrement"

  Scénario: Le badge signale l’approche puis le dépassement du délai
    Sachant que l’organisation "VÉLOCITÉ URBAINE" a soumis une demande au registre wallet le "14/10/2026"
    Et que l’organisation "LOCAVÉLO" a soumis une demande au registre wallet le "12/10/2026"
    Et que je suis un vérificateur du registre wallet
    Et que je me connecte
    Quand je me rends sur le chemin "/verification/registre-wallet"
    Alors la ligne "VÉLOCITÉ URBAINE" porte le badge "warning" "1 jour ouvré restant"
    Et la ligne "LOCAVÉLO" porte le badge "error" "Dépassé de 1 jour ouvré"

  Scénario: Seules les demandes en cours de vérification sont listées
    Sachant que l’organisation "BROUILLON SAS" a une demande au registre wallet au statut "draft"
    Et que l’organisation "INSCRITE SAS" a une demande au registre wallet au statut "validated"
    Et que je suis un vérificateur du registre wallet
    Et que je me connecte
    Quand je me rends sur le chemin "/verification/registre-wallet"
    Alors la page contient "Aucune demande n’attend de vérification."
    Et la page contient "la boîte du registre reçoit un courriel à chaque soumission"
    Et la page ne contient pas "BROUILLON SAS"
    Et la page ne contient pas "INSCRITE SAS"

  Scénario: Un vérificateur sans rôle d’instruction ne voit que l’onglet du registre
    Sachant que je suis un vérificateur du registre wallet
    Et que je me connecte
    Quand je me rends sur le chemin "/verification/registre-wallet"
    Alors le titre principal de la page contient "Demandes et enregistrements"
    Et les onglets du tableau de bord sont "Demandes d’enregistrement"

  Scénario: Un instructeur qui est aussi vérificateur passe d’un tableau de bord à l’autre
    Sachant que je suis un instructeur "API Entreprise"
    Et que j’ai aussi le rôle de vérificateur du registre wallet
    Et que je me connecte
    Quand je me rends sur mon tableau de bord instructeur
    Alors le titre principal de la page contient "Demandes, habilitations et enregistrements"
    Et les onglets du tableau de bord sont "Demandes d’habilitation, Liste des habilitations, Demandes d’enregistrement"
    Quand je clique sur "Demandes d’enregistrement"
    Alors la page contient "Aucune demande n’attend de vérification."
    Et l’onglet sélectionné est "Demandes d’enregistrement"

  Scénario: Le tableau de bord d’un instructeur ne change que par le nom de l’onglet
    Sachant que je suis un instructeur "API Entreprise"
    Et que je me connecte
    Quand je me rends sur mon tableau de bord instructeur
    Alors le titre principal de la page contient "Liste des demandes et habilitations"
    Et les onglets du tableau de bord sont "Demandes d’habilitation, Liste des habilitations"

  Scénario: Aucune demande au registre n’apparaît parmi les demandes d’habilitation
    Sachant que l’organisation "LOCAVÉLO" a soumis une demande au registre wallet le "12/10/2026"
    Et que je suis un manager de tout "dinum"
    Et que je me connecte
    Quand je me rends sur mon tableau de bord instructeur
    Alors la page ne contient pas "LOCAVÉLO"

  Scénario: Un instructeur sans le rôle de vérificateur n’a pas accès
    Sachant que je suis un instructeur "API Entreprise"
    Et que je me connecte
    Quand je me rends sur le chemin "/verification/registre-wallet"
    Alors il y a un message d'erreur contenant "Vous n'avez pas le droit d'accéder à cette page"

  Scénario: Le tableau défile seul quand l’écran est étroit
    Sachant que l’organisation "LOCAVÉLO" a soumis une demande au registre wallet le "12/10/2026"
    Et que je suis un vérificateur du registre wallet
    Et que je me connecte
    Quand je me rends sur le chemin "/verification/registre-wallet"
    Alors le tableau est contenu dans une zone de défilement du DSFR

  Scénario: Les deux badges d’une ligne sont au petit format
    Sachant que l’organisation "LOCAVÉLO" a soumis une demande au registre wallet le "12/10/2026"
    Et que je suis un vérificateur du registre wallet
    Et que je me connecte
    Quand je me rends sur le chemin "/verification/registre-wallet"
    Alors la ligne "LOCAVÉLO" porte 2 badges au petit format

  Scénario: Les onglets ne sont pas placés directement dans une grille
    Sachant que je suis un instructeur "API Entreprise"
    Et que j’ai aussi le rôle de vérificateur du registre wallet
    Et que je me connecte
    Quand je me rends sur mon tableau de bord instructeur
    Alors les onglets du tableau de bord ne sont pas dans une grille
    Quand je me rends sur le chemin "/verification/registre-wallet"
    Alors les onglets du tableau de bord ne sont pas dans une grille
