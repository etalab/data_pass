# language: fr

Fonctionnalité: Demandes inscrites et rejetées au registre wallet
  Le vérificateur retrouve une demande après sa décision.

  Scénario: Les demandes traitées sont listées, la décision la plus récente en premier
    Sachant que l’organisation "LOCAVÉLO" a une demande au registre wallet traitée au statut "validated" le "28/12/2026"
    Et que l’organisation "EXEMPLE ASSURANCES" a une demande au registre wallet traitée au statut "refused" le "29/12/2026"
    Et que l’organisation "PHARMA’LIEN" a soumis une demande au registre wallet le "27/12/2026"
    Et que je suis un vérificateur du registre wallet
    Et que je me connecte
    Quand je me rends sur le chemin "/verification/registre-wallet/enregistrements"
    Alors la liste des demandes traitées est, dans cet ordre :
      | Statut  | Organisation       | Certificats | Décision le |
      | Rejeté  | EXEMPLE ASSURANCES |             | 29/12/2026  |
      | Inscrit | LOCAVÉLO           |             | 28/12/2026  |
    Et la page contient "2 demandes traitées"
    Et la page ne contient pas "PHARMA’LIEN"
    Et l’onglet sélectionné est "Enregistrements"

  Scénario: Une décision prise juste après minuit est datée du jour à Paris
    Sachant que l’organisation "LOCAVÉLO" a une demande au registre wallet traitée au statut "validated" le "29/12/2026" à "00:30"
    Et que je suis un vérificateur du registre wallet
    Et que je me connecte
    Quand je me rends sur le chemin "/verification/registre-wallet/enregistrements"
    Alors la liste des demandes traitées est, dans cet ordre :
      | Organisation | Décision le |
      | LOCAVÉLO     | 29/12/2026  |

  Scénario: Une organisation inscrite pour un service et rejetée pour un autre a deux lignes
    Sachant que l’organisation "LOCAVÉLO" a, pour deux services, une demande inscrite et une demande rejetée
    Et que je suis un vérificateur du registre wallet
    Et que je me connecte
    Quand je me rends sur le chemin "/verification/registre-wallet/enregistrements"
    Alors la page contient "2 demandes traitées"

  Scénario: Une demande inscrite quitte la liste des demandes à vérifier
    Sachant que l’organisation "LOCAVÉLO" a soumis une demande au registre wallet le "12/10/2026"
    Et que la demande au registre de "LOCAVÉLO" a été inscrite
    Et que je suis un vérificateur du registre wallet
    Et que je me connecte
    Quand je me rends sur le chemin "/verification/registre-wallet"
    Alors la page ne contient pas "LOCAVÉLO"
    Quand je clique sur "Enregistrements"
    Alors la page contient "1 demande traitée"
    Et la page contient "LOCAVÉLO"

  Plan du scénario: Chaque ligne ouvre la demande en lecture seule
    Sachant que l’organisation "LOCAVÉLO" a une demande au registre wallet traitée au statut "<état>" le "28/12/2026"
    Et que je suis un vérificateur du registre wallet
    Et que je me connecte
    Quand je me rends sur le chemin "/verification/registre-wallet/enregistrements"
    Et que j’ouvre la demande du service "Vélocité Libre-service"
    Alors l’en-tête de la demande contient "<badge>"
    Et le dossier ne propose aucune saisie ni modification
    Et la page ne contient pas "Inscrire l’organisation"

    Exemples:
      | état      | badge   |
      | validated | Inscrit |
      | refused   | Rejeté  |

  Scénario: Une demande inscrite mène à son enregistrement
    Sachant que l’organisation "LOCAVÉLO" a soumis une demande au registre wallet le "12/10/2026"
    Et que la demande au registre de "LOCAVÉLO" a été inscrite
    Et que je suis un vérificateur du registre wallet
    Et que je me connecte
    Quand je me rends sur le chemin "/verification/registre-wallet/enregistrements"
    Et que j’ouvre la demande du service "Vélocité Libre-service"
    Et que j’ouvre l’enregistrement depuis la demande
    Alors je suis sur la page de l’enregistrement de "LOCAVÉLO"

  Scénario: Aucune demande traitée
    Sachant que je suis un vérificateur du registre wallet
    Et que je me connecte
    Quand je me rends sur le chemin "/verification/registre-wallet/enregistrements"
    Alors la page contient "Aucune demande n’a été inscrite ou rejetée."
    Et la page contient "Les demandes apparaissent ici après la décision d’un vérificateur."
    Et la page ne contient pas de tableau

  Scénario: Un instructeur sans le rôle de vérificateur n’a pas accès
    Sachant que je suis un instructeur "API Entreprise"
    Et que je me connecte
    Quand je me rends sur le chemin "/verification/registre-wallet/enregistrements"
    Alors il y a un message d'erreur contenant "Vous n'avez pas le droit d'accéder à cette page"

  Scénario: Un enregistrement n’apparaît pas parmi les habilitations
    Sachant que l’organisation "LOCAVÉLO" a soumis une demande au registre wallet le "12/10/2026"
    Et que la demande au registre de "LOCAVÉLO" a été inscrite
    Et que je suis un manager de tout "dinum"
    Et que je me connecte
    Quand je me rends sur le chemin "/instruction/tableau-de-bord/habilitations"
    Alors la page ne contient pas "LOCAVÉLO"
