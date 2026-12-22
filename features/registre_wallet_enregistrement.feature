# language: fr

Fonctionnalité: Page d’un enregistrement au registre wallet
  Une inscription au registre n’est pas une habilitation : le demandeur et le vérificateur
  la consultent sur la page de l’enregistrement.

  Contexte:
    Sachant que l’organisation "LOCAVÉLO" a soumis une demande au registre wallet le "12/10/2026"
    Et que le service de la demande au registre de "LOCAVÉLO" s’appelle "Vélocité Libre-service"

  @decisions_ouvertes
  Scénario: Le vérificateur arrive sur l’enregistrement avec une seule alerte
    Sachant que les décisions du vérificateur du registre wallet sont ouvertes
    Et que tous les points d’identité de la demande au registre de "LOCAVÉLO" sont conformes
    Et que je suis un vérificateur du registre wallet
    Et que je me connecte
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Et que je confirme l’inscription de l’organisation
    Alors je suis sur la page de l’enregistrement de "LOCAVÉLO"
    Et l’onglet sélectionné est "Enregistrement"
    Et la seule alerte de la page est "Organisation inscrite au registre"
    Et la page contient le lien "Revenir aux demandes à vérifier" vers "/verification/registre-wallet"

  Scénario: Sur l’onglet Vérification d’une demande inscrite, le bilan n’est pas une alerte
    Sachant que la demande au registre de "LOCAVÉLO" a été inscrite
    Et que je suis un vérificateur du registre wallet
    Et que je me connecte
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Alors la seule alerte de la page est "Organisation inscrite : les contrôles ne sont plus modifiables."
    Et le bilan des contrôles indique "8 conformes"

  Scénario: La page de l’enregistrement n’a que deux onglets
    Sachant que la demande au registre de "LOCAVÉLO" a été inscrite
    Et que je suis le demandeur de la demande au registre de "LOCAVÉLO"
    Et que je me connecte
    Quand je consulte l’enregistrement de "LOCAVÉLO"
    Alors les onglets de la demande sont "Enregistrement, Historique"
    Et la page contient "Vélocité Libre-service"
    Et la page contient "Enregistrement au registre des parties utilisatrices du wallet"
    Et la page contient "Inscrit"
    Et la page ne contient pas "Revenir aux demandes à vérifier"
    Et la page ne contient pas "Habilitation E"

  Scénario: Quelqu’un d’extérieur à l’organisation ne voit pas l’enregistrement
    Sachant que la demande au registre de "LOCAVÉLO" a été inscrite
    Et que je suis un demandeur
    Et que je me connecte
    Quand je consulte l’enregistrement de "LOCAVÉLO"
    Alors il y a un message d'erreur contenant "Vous n'avez pas le droit d'accéder à cette page"
    Et la page ne contient pas "Vélocité Libre-service"

  Scénario: La demande inscrite n’a pas d’onglet « Habilitations »
    Sachant que la demande au registre de "LOCAVÉLO" a été inscrite
    Et que je suis le demandeur de la demande au registre de "LOCAVÉLO"
    Et que je me connecte
    Quand je consulte le récapitulatif de la demande au registre de "LOCAVÉLO"
    Alors les onglets de la demande sont "Demande, Historique"

  Scénario: L’historique du demandeur ne parle pas d’habilitation
    Sachant que la demande au registre de "LOCAVÉLO" a été inscrite
    Et que je suis le demandeur de la demande au registre de "LOCAVÉLO"
    Et que je me connecte
    Quand je consulte l’historique de la demande au registre de "LOCAVÉLO"
    Alors la page contient "Registre wallet a validé la demande."
    Et la page ne contient pas "a approuvé la demande"
    Et la page ne contient pas "Consulter l’habilitation"
    Et la page ne contient pas "Consulter l'habilitation"

  Plan du Scénario: Aucune page d’habilitation n’existe pour un enregistrement
    Sachant que la demande au registre de "LOCAVÉLO" a été inscrite
    Et que je suis le demandeur de la demande au registre de "LOCAVÉLO"
    Et que je me connecte
    Quand je consulte la page "<page>" de l’enregistrement de "LOCAVÉLO"
    Alors je suis sur la page de l’enregistrement de "LOCAVÉLO"

    Exemples:
      | page                        |
      | habilitation                |
      | historique de habilitation  |
      | habilitations associées     |
      | habilitations de la demande |

  Scénario: L’historique de l’enregistrement ne montre pas les contrôles au demandeur
    Sachant que la demande au registre de "LOCAVÉLO" a été inscrite
    Et que je suis le demandeur de la demande au registre de "LOCAVÉLO"
    Et que je me connecte
    Quand je consulte l’enregistrement de "LOCAVÉLO"
    Alors l’historique de l’enregistrement contient "Registre wallet a validé la demande."
    Et l’historique de l’enregistrement ne contient pas "Code pays"

  Scénario: Le tableau de bord range l’enregistrement dans son propre onglet
    Sachant que la demande au registre de "LOCAVÉLO" a été inscrite
    Et que je suis le demandeur de la demande au registre de "LOCAVÉLO"
    Et que je me connecte
    Quand je me rends sur le chemin "/tableau-de-bord/enregistrements"
    Alors les onglets du tableau de bord sont "Les demandes en cours, Les habilitations délivrées, Mes enregistrements"
    Et l’onglet sélectionné est "Mes enregistrements"
    Et la page contient "Enregistrements actifs"
    Et la carte de l’enregistrement de "LOCAVÉLO" contient "Vélocité Libre-service"
    Et la carte de l’enregistrement de "LOCAVÉLO" contient "Enregistrement au registre des parties utilisatrices du wallet"
    Et la carte de l’enregistrement de "LOCAVÉLO" contient "Inscrit le"
    Et la carte de l’enregistrement de "LOCAVÉLO" mène à la page de l’enregistrement
    Et la page ne contient pas "Habilitation à Registre"

  Scénario: L’onglet des habilitations ne liste pas l’enregistrement
    Sachant que la demande au registre de "LOCAVÉLO" a été inscrite
    Et que je suis le demandeur de la demande au registre de "LOCAVÉLO"
    Et que je me connecte
    Quand je me rends sur le chemin "/tableau-de-bord/habilitations"
    Alors la page ne contient pas "Vélocité Libre-service"
    Et la page contient "Vous n’avez pas encore d’habilitations"

  Scénario: Le tableau de bord s’ouvre sur les enregistrements quand il n’y a rien d’autre
    Sachant que la demande au registre de "LOCAVÉLO" a été inscrite
    Et que je suis le demandeur de la demande au registre de "LOCAVÉLO"
    Et que je me connecte
    Quand je me rends sur le chemin "/tableau-de-bord"
    Alors l’onglet sélectionné est "Mes enregistrements"

  Scénario: Sans enregistrement, le tableau de bord garde ses deux onglets
    Sachant que je suis le demandeur de la demande au registre de "LOCAVÉLO"
    Et que je me connecte
    Quand je me rends sur le chemin "/tableau-de-bord/demandes"
    Alors les onglets du tableau de bord sont "Les demandes en cours, Les habilitations délivrées"

  Scénario: La page de l’enregistrement montre les utilisations prévues
    Sachant que la demande au registre de "LOCAVÉLO" a été inscrite
    Et que je suis le demandeur de la demande au registre de "LOCAVÉLO"
    Et que je me connecte
    Quand je consulte l’enregistrement de "LOCAVÉLO"
    Alors la page contient "Vérifier la majorité"

  Scénario: La page de l’enregistrement se termine par les conditions acceptées, côté demandeur
    Sachant que la demande au registre de "LOCAVÉLO" a été inscrite
    Et que je suis le demandeur de la demande au registre de "LOCAVÉLO"
    Et que je me connecte
    Quand je consulte l’enregistrement de "LOCAVÉLO"
    Alors l’enregistrement se termine par les conditions acceptées :
      | J’ai pris connaissance de la politique d’enregistrement et des conditions d’utilisation du registre, et je les valide. |
      | Je certifie que ces informations sont exactes et je m’engage à les tenir à jour.                                      |

  Scénario: La page de l’enregistrement se termine par les conditions acceptées, côté vérificateur
    Sachant que la demande au registre de "LOCAVÉLO" a été inscrite
    Et que je suis un vérificateur du registre wallet
    Et que je me connecte
    Quand je consulte l’enregistrement de "LOCAVÉLO"
    Alors l’enregistrement se termine par les conditions acceptées :
      | J’ai pris connaissance de la politique d’enregistrement et des conditions d’utilisation du registre, et je les valide. |
      | Je certifie que ces informations sont exactes et je m’engage à les tenir à jour.                                      |

  Scénario: L’historique de l’instruction garde l’auteur de l’inscription
    Sachant que la demande au registre de "LOCAVÉLO" a été inscrite
    Et que je suis un agent avec le rôle "instructor" sur le registre wallet
    Et que je me connecte
    Quand je consulte l’historique d’instruction de la demande au registre de "LOCAVÉLO"
    Alors la page contient "a approuvé la demande"
    Et la page ne contient pas "Registre wallet a validé la demande."

  Scénario: Un instructeur peut révoquer l’enregistrement
    Sachant que la demande au registre de "LOCAVÉLO" a été inscrite
    Et que je suis un agent avec le rôle "instructor" sur le registre wallet
    Et que je me connecte
    Quand je consulte l’enregistrement de "LOCAVÉLO"
    Alors la page contient "Révoquer"

  Scénario: Le demandeur peut contacter le support quand l’enregistrement est révoqué
    Sachant que la demande au registre de "LOCAVÉLO" a été inscrite
    Et que l’enregistrement de "LOCAVÉLO" est révoqué
    Et que je suis le demandeur de la demande au registre de "LOCAVÉLO"
    Et que je me connecte
    Quand je consulte l’enregistrement de "LOCAVÉLO"
    Alors la page contient "Contacter le support"
    Et la page ne contient pas "Révoquer"

  Scénario: Un rapporteur est envoyé vers la demande côté instruction
    Sachant que la demande au registre de "LOCAVÉLO" a été inscrite
    Et que je suis un agent avec le rôle "reporter" sur le registre wallet
    Et que je me connecte
    Quand je consulte l’enregistrement de "LOCAVÉLO"
    Alors "Voir la demande" mène à la demande d’instruction de "LOCAVÉLO"

  Scénario: Sans enregistrement, l’onglet demandé directement dit qu’il est vide
    Sachant que je suis le demandeur de la demande au registre de "LOCAVÉLO"
    Et que je me connecte
    Quand je me rends sur le chemin "/tableau-de-bord/enregistrements"
    Alors l’onglet sélectionné est "Mes enregistrements"
    Et la page contient "Vous n’avez pas encore d’enregistrements"

  Scénario: L’historique de l’enregistrement montre les contrôles au vérificateur
    Sachant que la demande au registre de "LOCAVÉLO" a été inscrite
    Et que je suis un vérificateur du registre wallet
    Et que je me connecte
    Quand je consulte l’enregistrement de "LOCAVÉLO"
    Alors l’historique de l’enregistrement contient "a classé le point « Code pays » conforme."

  Plan du Scénario: La révocation d’un enregistrement ne parle pas d’habilitation (DPP-481)
    Sachant que la demande au registre de "LOCAVÉLO" a été inscrite
    Et que je suis un agent avec le rôle "instructor" sur le registre wallet
    Et que je me connecte
    Quand j’ouvre la fenêtre de révocation depuis "<origine>" de "LOCAVÉLO"
    Alors la fenêtre de révocation contient "Révocation de l’enregistrement"
    Et la fenêtre de révocation contient "Vous êtes sur le point de révoquer l’enregistrement « Vélocité Libre-service »"
    Et la fenêtre de révocation ne contient pas "habilitation"
    Quand je confirme la révocation de l’enregistrement
    Alors la page contient "L’enregistrement Vélocité Libre-service a été révoqué"
    Et la page ne contient pas "L'habilitation Vélocité Libre-service a été révoquée"

    Exemples:
      | origine        |
      | enregistrement |
      | demande        |
