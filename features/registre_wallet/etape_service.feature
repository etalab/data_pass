# language: fr

Fonctionnalité: Registre wallet, étape « Le service »
  Le demandeur nomme et décrit le service qui demandera des données au wallet (DPP-208).

  Contexte:
    Sachant que je suis un demandeur de la commune de Clamart
    Et que je me connecte
    Quand je démarre une demande au registre wallet
    Et je remplis l’étape « L’organisation » du registre wallet

  Scénario: L’étape présente le service et son habilitation en lecture seule (CA7)
    Alors la page contient "Étape 2/4"
    Et la page contient "Quel service demandera des données au wallet ?"
    Et la page contient "Aperçu dans le wallet"
    Et la page contient "Habilitation du service"
    Et la page contient "Fournisseur de services (Service_Provider)"
    Et la page ne contient pas "Ajouter un service"

  Scénario: Le service est enregistré dans le brouillon, avec l’habilitation Service_Provider (CA1)
    Quand je décris le service "Vélocité Libre-service" avec l’identifiant "libre-service"
    Et je clique sur "Suivant"
    Alors la page ne contient pas "à corriger avant de continuer"
    Quand je remplis l’étape « Les utilisations prévues » du registre wallet
    Et je remplis l’étape « Les contacts » du registre wallet
    Alors la page contient "Vélocité Libre-service"
    Et la page contient "libre-service"
    Et la page contient "Location de vélos en libre-service dans la métropole de Lyon."
    Et la page contient "Justificatif du nom"
    Et la page contient "dummy.pdf (non publié)"
    Et il y a un lien "dummy.pdf" dans le bloc de résumé "Le service"
    Et la page contient "Fournisseur de services (Service_Provider)"

  Scénario: Un nom de 51 caractères garde le demandeur sur l’étape (CA2)
    Quand je décris le service "Vélocité Libre-service de la métropole de Lyon 2026" avec l’identifiant "libre-service"
    Et je clique sur "Suivant"
    Alors la page contient "Un point à corriger avant de continuer"
    Et la page contient "Étape 2/4"
    Et la page contient "Quel service demandera des données au wallet ?"
    Et la page contient "51/50 caractères"
    Et la page contient "Le nom du service compte 51 caractères. Raccourcissez-le à 50 caractères au plus."

  Scénario: Un identifiant déjà utilisé par un service en cours de vérification est refusé (CA3)
    Sachant qu'un autre service de mon organisation, "en cours de vérification", utilise l’identifiant "libre-service"
    Quand je décris le service "Vélocité Libre-service" avec l’identifiant "libre-service"
    Et je clique sur "Suivant"
    Alors la page contient "Un point à corriger avant de continuer"
    Et la page contient "Un service d’un établissement de votre organisation utilise déjà cet identifiant. Ajoutez un mot pour le distinguer, par exemple libre-service-velo."

  Scénario: Un identifiant porté par le brouillon d’une autre personne ne bloque pas (CA9)
    Sachant qu'un autre service de mon organisation, "en brouillon", utilise l’identifiant "libre-service"
    Quand je décris le service "Vélocité Libre-service" avec l’identifiant "libre-service"
    Et je clique sur "Suivant"
    Alors la page ne contient pas "à corriger avant de continuer"
    Et la page contient "Étape 3/4"

  Scénario: Une description « test » garde le demandeur sur l’étape (CA4)
    Quand je décris le service "Vélocité Libre-service" avec l’identifiant "libre-service"
    Et je remplis "Description du service" avec "test"
    Et je clique sur "Suivant"
    Alors la page contient "Un point à corriger avant de continuer"
    Et la page contient "Description du service : 15 caractères au moins, avec des mots"

  Scénario: Un nom absent du répertoire Sirene demande un justificatif
    Quand je décris le service "Vélocité Libre-service" avec l’identifiant "libre-service" sans justificatif
    Et je clique sur "Suivant"
    Alors la page contient "Un point à corriger avant de continuer"
    Et la page contient "Justificatif du nom du service : joignez un document"
    Et la page contient "Joignez un document qui montre que votre organisation utilise ce nom."
    Et la page contient "Ce nom ne correspond à aucun nom de votre organisation dans le répertoire Sirene"

  Scénario: Un nom du répertoire Sirene dispense du justificatif
    Quand je décris le service "Mairie" avec l’identifiant "mairie" sans justificatif
    Et je clique sur "Enregistrer"
    Alors la page contient "Ce nom correspond à l’enseigne de votre organisation dans le répertoire Sirene : vous n’avez pas de justificatif à joindre."
    Et la page ne contient pas "Justificatif du nom du service"
    Quand je clique sur "Suivant"
    Alors la page ne contient pas "à corriger avant de continuer"
    Et la page ne contient pas "Justificatif du nom"

  Scénario: Sans JavaScript, l’identifiant vide est proposé à partir du nom (RG3)
    Quand je décris le service "Vélo Été" avec l’identifiant ""
    Et je clique sur "Enregistrer"
    Alors le champ "Identifiant du service" contient "velo-ete"

  @javascript
  Scénario: L’identifiant suit le nom tant que le demandeur ne l’a pas modifié (CA8)
    Quand je saisis "Vélo Été" dans "Nom du service"
    Alors le champ "Identifiant du service" contient "velo-ete"
    Et la page contient "8/50 caractères"
    Quand je saisis "mon-service" dans "Identifiant du service"
    Et je saisis "Vélo Été Lyon" dans "Nom du service"
    Alors le champ "Identifiant du service" contient "mon-service"
    Quand je saisis "" dans "Identifiant du service"
    Alors le champ "Identifiant du service" contient "velo-ete-lyon"

  @javascript
  Scénario: Le demandeur efface l’identifiant proposé pour taper le sien (CA8)
    Quand je tape au clavier "Vélo Été" dans le champ "Nom du service"
    Et j’efface au clavier le champ "Identifiant du service" puis tape "mon-service"
    Alors le champ "Identifiant du service" contient "mon-service"
    Quand je quitte le champ "Identifiant du service"
    Alors le champ "Identifiant du service" contient "mon-service"

  @javascript
  Scénario: Le navigateur propose le même identifiant que le serveur pour les lettres sans accent décomposable (RG3)
    Quand je saisis "Straße Øst" dans "Nom du service"
    Alors le champ "Identifiant du service" contient "strasse-ost"

  @javascript
  Scénario: Le format de l’identifiant est contrôlé dès que le demandeur quitte le champ (RG6)
    Quand je saisis "Libre_Service" dans "Identifiant du service"
    Et je quitte le champ "Identifiant du service"
    Alors la page contient "L’identifiant n’accepte que des lettres minuscules sans accent et des chiffres, avec un seul tiret entre les mots"

  @javascript
  Scénario: L’erreur posée en quittant un champ est annoncée au lecteur d’écran, avec le nom du champ (CA5)
    Quand je saisis "Libre_Service" dans "Identifiant du service"
    Et je quitte le champ "Identifiant du service"
    Alors le lecteur d’écran annonce "Identifiant du service : L’identifiant n’accepte que des lettres minuscules"

  @javascript
  Scénario: Le message d’erreur du serveur disparaît dès que le demandeur corrige le champ (RG6)
    Quand je décris le service "Vélocité Libre-service de la métropole de Lyon 2026" avec l’identifiant "libre-service"
    Et je clique sur "Suivant"
    Alors le serveur refuse le champ "Nom du service" avec le message "Le nom du service compte 51 caractères"
    Quand je saisis "Vélocité Libre-service" dans "Nom du service"
    Et je quitte le champ "Nom du service"
    Alors le champ "Nom du service" n’a plus de message d’erreur

  @javascript
  Scénario: Le message d’erreur du serveur reste quand le demandeur traverse le champ sans le changer (RG6)
    Sachant qu'un autre service de mon organisation, "en cours de vérification", utilise l’identifiant "libre-service"
    Quand je décris le service "Vélocité Libre-service" avec l’identifiant "libre-service"
    Et je clique sur "Suivant"
    Alors la page contient "utilise déjà cet identifiant"
    Quand je quitte le champ "Identifiant du service"
    Alors le champ "Identifiant du service" a pour message d’erreur "utilise déjà cet identifiant"

  @javascript
  Scénario: Le justificatif du nom suit la saisie du nom
    Alors la page ne contient pas "Justificatif du nom du service"
    Quand je saisis "Commune de Clamart" dans "Nom du service"
    Alors la page contient "Ce nom correspond à la dénomination de votre organisation dans le répertoire Sirene"
    Et la page ne contient pas "Justificatif du nom du service"
    Quand je saisis "Portail famille de Clamart" dans "Nom du service"
    Alors la page contient "Justificatif du nom du service"
    Et la page ne contient pas "Ce nom correspond"

  @javascript
  Scénario: Le justificatif choisi reste joint quand le nom change encore (RG7)
    Quand je saisis "Portail des seniors" dans "Nom du service"
    Et je remplis "Justificatif du nom du service" avec le fichier "spec/fixtures/dummy.pdf"
    Et je saisis "Portail des aînés" dans "Nom du service"
    Alors le champ "Identifiant du service" contient "portail-des-aines"
    Quand je saisis "Inscriptions aux activités des aînés de Clamart." dans "Description du service"
    Et je clique sur "Suivant"
    Et je remplis l’étape « Les utilisations prévues » du registre wallet
    Et je remplis l’étape « Les contacts » du registre wallet
    Alors la page ne contient pas "à corriger avant de continuer"
    Et la page contient "Portail des aînés"
    Et la page contient "dummy.pdf (non publié)"

  Scénario: Le justificatif joint reste joint quand un autre champ est en erreur (RG7)
    Quand je décris le service "Vélocité Libre-service" avec l’identifiant "libre-service"
    Et je remplis "Description du service" avec ""
    Et je clique sur "Suivant"
    Alors la page contient "Un point à corriger avant de continuer"
    Et la page contient "Fichier joint : dummy.pdf"
    Quand je remplis "Description du service" avec "Location de vélos en libre-service."
    Et je clique sur "Suivant"
    Et je remplis l’étape « Les utilisations prévues » du registre wallet
    Et je remplis l’étape « Les contacts » du registre wallet
    Alors la page contient "dummy.pdf (non publié)"

  Scénario: Quand le répertoire Sirene ne répond pas, le justificatif le dit (RG7)
    Sachant que j’ai un brouillon du registre wallet dont l’identité n’a pas pu être récupérée
    Quand je reprends mon brouillon du registre wallet
    Et je remplis l’étape « L’organisation » du registre wallet
    Et je décris le service "Mairie" avec l’identifiant "mairie" sans justificatif
    Et je clique sur "Suivant"
    Alors la page contient "Justificatif du nom du service : joignez un document"
    Et la page contient "Le répertoire Sirene ne répond pas : nous ne pouvons pas comparer ce nom à ceux de votre organisation."
    Et la page ne contient pas "Ce nom ne correspond à aucun nom de votre organisation"
