# language: fr

Fonctionnalité: Registre wallet, consulter sa demande d’enregistrement soumise
  Le demandeur relit sa demande après la soumission, en lecture seule, et suit son état.

  Scénario: L’auteur relit sa demande soumise, sans rien pouvoir modifier (CA1, CA8)
    Sachant que je suis un demandeur de la commune de Clamart
    Et que ma demande au registre wallet a été soumise le "12/10/2026"
    Et que je me connecte
    Quand je consulte ma demande au registre wallet
    Alors l’en-tête de la demande contient "Enregistrement d’une partie utilisatrice"
    Et l’en-tête de la demande contient "Registre des parties utilisatrices du wallet"
    Et l’en-tête de la demande contient "En cours de vérification"
    Et l’en-tête de la demande contient "Soumise le 12/10/2026"
    Et les onglets de la demande sont "Demande, Historique"
    Et l’onglet sélectionné est "Demande"
    Et la page contient "Le registre vérifie votre organisation et vous répond dans les meilleurs délais"
    Et le dossier présente tous les blocs d’une demande au registre
    Et le dossier se termine par les conditions acceptées :
      | J’ai pris connaissance de la politique d’enregistrement et des conditions d’utilisation du registre, et je les valide. |
      | Je certifie que ces informations sont exactes et je m’engage à les tenir à jour.                                      |
    Et la case de la politique d’enregistrement renvoie vers la politique publiée, dans une nouvelle fenêtre
    Et le dossier ne propose aucune saisie ni modification
    Et la page ne contient pas de lien "Messagerie"

  Scénario: Un collègue de la même organisation au rattachement vérifié la lit en lecture seule (CA3)
    Sachant que je suis un demandeur de la commune de Clamart
    Et que dans ma commune un collègue a soumis une demande au registre wallet
    Et que je me connecte
    Quand je consulte la demande au registre de mon collègue
    Alors les onglets de la demande sont "Demande, Historique"
    Et le dossier ne propose aucune saisie ni modification

  Scénario: Un membre d’une autre organisation, qui n’est pas contact, n’y a pas accès (CA2)
    Sachant que je suis un demandeur de l’établissement "32816124500027"
    Et que dans la commune de Clamart un collègue a soumis une demande au registre wallet
    Et que je me connecte
    Quand je consulte la demande au registre de mon collègue
    Alors la demande au registre de mon collègue m’est refusée

  Scénario: Un membre de la même organisation au rattachement non vérifié n’y a pas accès (CA4)
    Sachant que je suis un demandeur de la commune de Clamart
    Et que dans ma commune un collègue a soumis une demande au registre wallet
    Et que je me connecte
    Et que mon rattachement à l’organisation n’est pas vérifié
    Quand je consulte la demande au registre de mon collègue
    Alors la demande au registre de mon collègue m’est refusée

  Scénario: Un membre d’un autre établissement de la même entreprise n’y a pas accès (CA5)
    Sachant que je suis un demandeur de l’établissement "21920023599990"
    Et que dans la commune de Clamart un collègue a soumis une demande au registre wallet
    Et que je me connecte
    Quand je consulte la demande au registre de mon collègue
    Alors la demande au registre de mon collègue m’est refusée

  Scénario: Un contact déclaré d’une autre organisation la lit s’il se connecte (RG3)
    Sachant que je suis un demandeur de l’établissement "32816124500027"
    Et que dans la commune de Clamart un collègue a soumis une demande au registre wallet
    Et que je suis le contact technique de la demande de mon collègue
    Et que je me connecte
    Quand je consulte la demande au registre de mon collègue
    Alors les onglets de la demande sont "Demande, Historique"

  Scénario: Une demande archivée avant toute soumission s’ouvre sans date de soumission
    Sachant que je suis un demandeur de la commune de Clamart
    Et que j’ai archivé ma demande au registre wallet avant de l’avoir soumise
    Et que je me connecte
    Quand je consulte ma demande au registre wallet
    Alors les onglets de la demande sont "Demande, Historique"
    Et la page ne contient pas "Soumise le"
    Et la page ne contient pas "Le registre vérifie votre organisation"
