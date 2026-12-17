# language: fr

Fonctionnalité: Soumission d'une demande d'habilitation Produits DINUM
  Contexte:
    Sachant que je suis un demandeur
    Et que je me connecte
    Et que je démarre une nouvelle demande d'habilitation "Éligibilité d'accès aux produits et services mis à disposition par la DINUM"

  Scénario: Je soumets une demande valide avec une URL de cadre juridique
    Alors la page contient "organisme sous tutelle de l’État"
    Et la page ne contient pas "sous tutelle d’une autre administration"

    * je remplis "Nature juridique de votre structure" avec "Établissement public administratif"
    * je remplis "Veuillez nous indiquer l’URL du texte justificatif" avec "https://exemple.gouv.fr/cadre-juridique"
    * je clique sur "Suivant"

    * je remplis les informations du contact "Délégué à la protection des données" avec :
      | Nom    | Prénom  | Courriel               |
      | Dupont | Jacques | dupont.jacques@gouv.fr |
    * je remplis les informations du contact "Responsable de l’administration" avec :
      | Nom    | Prénom | Courriel            |
      | Dupont | Jean   | dupont.jean@gouv.fr |
    * je remplis les informations du contact "Contact référent des outils numériques de l’administration" avec :
      | Nom    | Prénom | Courriel            |
      | Dupont | Marc   | dupont.marc@gouv.fr |
    * je clique sur "Suivant"

    Alors la page contient "Le cadre juridique de mise à disposition des produits et services opérés par la DINUM"
    Et la page contient "URL du texte justificatif"
    Et la page ne contient pas "Précisions sur la nature de l’organisme"
    Et la page ne contient pas "Lien relatif au traitement"

    * je coche "Je confirme que le délégué à la protection des données de mon organisation est informé de ma demande."
    * je coche "Je confirme que le responsable de l’administration de mon organisation est informé de ma demande."
    * je clique sur "Soumettre la demande d'habilitation"

    Alors il y a un message de succès contenant "soumise avec succès"

  Scénario: Je soumets une demande valide avec un document justificatif
    * je remplis "Nature juridique de votre structure" avec "Établissement public administratif"
    * je remplis "Fournissez un document justificatif" avec le fichier "spec/fixtures/dummy.pdf"
    * je clique sur "Suivant"

    * je remplis les informations du contact "Délégué à la protection des données" avec :
      | Nom    | Prénom  | Courriel               |
      | Dupont | Jacques | dupont.jacques@gouv.fr |
    * je remplis les informations du contact "Responsable de l’administration" avec :
      | Nom    | Prénom | Courriel            |
      | Dupont | Jean   | dupont.jean@gouv.fr |
    * je remplis les informations du contact "Contact référent des outils numériques de l’administration" avec :
      | Nom    | Prénom | Courriel            |
      | Dupont | Marc   | dupont.marc@gouv.fr |
    * je clique sur "Suivant"

    Alors la page contient "Le cadre juridique de mise à disposition des produits et services opérés par la DINUM"
    Et la page contient "Document justificatif"
    Et la page contient "dummy.pdf"
    Et la page ne contient pas "Document relatif au traitement"

    * je coche "Je confirme que le délégué à la protection des données de mon organisation est informé de ma demande."
    * je coche "Je confirme que le responsable de l’administration de mon organisation est informé de ma demande."
    * je clique sur "Soumettre la demande d'habilitation"

    Alors il y a un message de succès contenant "soumise avec succès"

  Scénario: Le cadre juridique est bloqué sans URL ni document justificatif
    * je remplis "Nature juridique de votre structure" avec "Établissement public administratif"
    * je clique sur "Suivant"

    Alors il y a au moins une erreur sur un champ

  Scénario: Je précise la nature de mon organisme
    * je remplis "Nature juridique de votre structure" avec "Établissement public administratif"
    * je remplis "Veuillez nous indiquer l’URL du texte justificatif" avec "https://exemple.gouv.fr/cadre-juridique"
    * je remplis "Si cela vous semble nécessaire, vous pouvez apporter des précisions sur la nature de votre organisme" avec "Groupement rattaché au ministère de la Culture"
    * je clique sur "Suivant"

    * je remplis les informations du contact "Délégué à la protection des données" avec :
      | Nom    | Prénom  | Courriel               |
      | Dupont | Jacques | dupont.jacques@gouv.fr |
    * je remplis les informations du contact "Responsable de l’administration" avec :
      | Nom    | Prénom | Courriel            |
      | Dupont | Jean   | dupont.jean@gouv.fr |
    * je remplis les informations du contact "Contact référent des outils numériques de l’administration" avec :
      | Nom    | Prénom | Courriel            |
      | Dupont | Marc   | dupont.marc@gouv.fr |
    * je clique sur "Suivant"

    Alors la page contient "Précisions sur la nature de l’organisme"
    Et la page contient "Groupement rattaché au ministère de la Culture"

    * je coche "Je confirme que le délégué à la protection des données de mon organisation est informé de ma demande."
    * je coche "Je confirme que le responsable de l’administration de mon organisation est informé de ma demande."
    * je clique sur "Soumettre la demande d'habilitation"

    Alors il y a un message de succès contenant "soumise avec succès"

    Quand un instructeur a validé la demande d'habilitation
    Et que je me rends sur l'habilitation validée
    Alors la page contient "Précisions sur la nature de l’organisme"
    Et la page contient "Groupement rattaché au ministère de la Culture"

  @AvecCourriels
  Scénario: La convention est transmise au contact référent des outils numériques à la validation
    * je remplis "Nature juridique de votre structure" avec "Établissement public administratif"
    * je remplis "Veuillez nous indiquer l’URL du texte justificatif" avec "https://exemple.gouv.fr/cadre-juridique"
    * je clique sur "Suivant"

    * je remplis les informations du contact "Délégué à la protection des données" avec :
      | Nom    | Prénom  | Courriel               |
      | Dupont | Jacques | dupont.jacques@gouv.fr |
    * je remplis les informations du contact "Responsable de l’administration" avec :
      | Nom    | Prénom | Courriel            |
      | Dupont | Jean   | dupont.jean@gouv.fr |
    * je remplis les informations du contact "Contact référent des outils numériques de l’administration" avec :
      | Nom    | Prénom | Courriel            |
      | Dupont | Marc   | dupont.marc@gouv.fr |
    * je clique sur "Suivant"

    * je coche "Je confirme que le délégué à la protection des données de mon organisation est informé de ma demande."
    * je coche "Je confirme que le responsable de l’administration de mon organisation est informé de ma demande."
    * je clique sur "Soumettre la demande d'habilitation"

    Quand un instructeur a validé la demande d'habilitation
    Alors un email est envoyé contenant "convention de mise à disposition"
