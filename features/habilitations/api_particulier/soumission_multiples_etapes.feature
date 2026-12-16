# language: fr

Fonctionnalité: Soumission d'une demande d'habilitation API Particulier (en plusieurs étapes)
  Contexte:
    Sachant que je suis un demandeur
    Et que je me connecte

  Scénario: Je soumets une demande d'habilitation libre valide
    Quand je veux remplir une demande pour "API Particulier" via le formulaire "Demande libre"
    Et que je clique sur "Débuter ma demande"
    Et la page ne contient pas "Nous avons pré-rempli des informations pour vous aider"

    * je renseigne les infos de bases du projet
    * je clique sur "Suivant"

    * je renseigne le cadre légal
    * je clique sur "Suivant"

    * je clique sur "Suivant"

    * je coche "Quotient familial CAF & MSA"
    * je clique sur "Suivant"

    * je renseigne les infos concernant les données personnelles
    * je clique sur "Suivant"

    * je renseigne les informations du délégué à la protection des données
    * je renseigne les informations du contact technique
    * je renseigne les informations du contact métier

    * je clique sur "Suivant"

    * j'adhère aux conditions générales
    * je clique sur "Soumettre la demande d'habilitation"

    Alors il y a un message de succès contenant "soumise avec succès"
    Et je suis sur la page "Demandes et habilitations"

  Plan du scénario: Je soumets une demande d'habilitation pour un cas d'usage sans éditeur où je dois préciser le cadre légal et le lien vers la délibération, avec le choix de la modalité
    Quand je veux remplir une demande pour "API Particulier" via le formulaire "<Nom du formulaire>"
    Et que je clique sur "Débuter ma demande"

    * je renseigne les infos de bases du projet
    * je clique sur "Suivant"

    * je remplis "données" avec "Article 42"

    * je remplis "URL" avec "https://legifrance.gouv.fr/affichCodeArticle.do?idArticle=LEGIARTI000006430983&cidTexte=LEGITEXT000006070721"
    * je clique sur "Suivant"

    * je clique sur "Suivant"

    * je coche "Quotient familial CAF & MSA"
    * je clique sur "Suivant"

    * je renseigne les infos concernant les données personnelles
    * je clique sur "Suivant"

    * je renseigne les informations du délégué à la protection des données
    * je renseigne les informations du contact technique
    * je renseigne les informations du contact métier

    * je clique sur "Suivant"

    * j'adhère aux conditions générales
    * je clique sur "Soumettre la demande d'habilitation"

    Alors il y a un message de succès contenant "soumise avec succès"
    Et je suis sur la page "Demandes et habilitations"

    Exemples:
      | Nom du formulaire                                        |
      | Aides facultatives régionales                            |
      | Aides facultatives départementales                       |
      | Tarification cantine collèges                            |
      | Aides sociales des CCAS dont aides facultatives          |
      | Tarification des transports                              |

  Plan du scénario: Je soumets une demande d'habilitation pour un cas d'usage sans éditeur où je dois préciser le cadre légal et le lien vers la délibération, sans le choix de la modalité
    Quand je veux remplir une demande pour "API Particulier" via le formulaire "<Nom du formulaire>"
    Et que je clique sur "Débuter ma demande"

    * je renseigne les infos de bases du projet
    * je clique sur "Suivant"

    * je remplis "Description du cadre juridique autorisant à traiter les données*" avec "Article 42"
    * je remplis "Indiquez une URL vers la délibération" avec "https://legifrance.gouv.fr/affichCodeArticle.do?idArticle=LEGIARTI000006430983&cidTexte=LEGITEXT000006070721"
    * je clique sur "Suivant"

    * je coche "Quotient familial CAF & MSA"
    * je clique sur "Suivant"

    * je renseigne les infos concernant les données personnelles
    * je clique sur "Suivant"

    * je renseigne les informations du délégué à la protection des données
    * je renseigne les informations du contact technique
    * je renseigne les informations du contact métier

    * je clique sur "Suivant"

    * j'adhère aux conditions générales
    * je clique sur "Soumettre la demande d'habilitation"

    Alors il y a un message de succès contenant "soumise avec succès"
    Et je suis sur la page "Demandes et habilitations"

    Exemples:
      | Nom du formulaire                                        |
      | Tarification sociale des services municipaux à l’enfance |

  Scénario: Je soumets une demande d'habilitation pour le cas d'usage "Tarification cantine lycées"
    Quand je veux remplir une demande pour "API Particulier" via le formulaire "Tarification cantine lycées"
    Et que je clique sur "Débuter ma demande"

    * je renseigne les infos de bases du projet
    * je clique sur "Suivant"

    * je remplis "Précisez la nature et les références du texte vous autorisant à traiter les données" avec "Article 42"
    * je remplis "URL du texte relatif au traitement" avec "https://legifrance.gouv.fr/affichCodeArticle.do?idArticle=LEGIARTI000006430983&cidTexte=LEGITEXT000006070721"
    * je clique sur "Suivant"

    * je clique sur "Suivant"

    * je coche "Quotient familial CAF & MSA"
    * je clique sur "Suivant"

    * je renseigne les infos concernant les données personnelles
    * je clique sur "Suivant"

    * je renseigne les informations du délégué à la protection des données
    * je renseigne les informations du contact technique
    * je renseigne les informations du contact métier

    * je clique sur "Suivant"

    * j'adhère aux conditions générales
    * je clique sur "Soumettre la demande d'habilitation"

    Alors il y a un message de succès contenant "soumise avec succès"
    Et je suis sur la page "Demandes et habilitations"

  Scénario: Je soumets une demande d'habilitation pour le cas d'usage "Aides sociales des CCAS"
    Quand je veux remplir une demande pour "API Particulier" via le formulaire "Aides sociales des CCAS"
    Et que je clique sur "Débuter ma demande"

    * je renseigne les infos de bases du projet
    * je clique sur "Suivant"

    * je clique sur "Suivant"

    * je coche "Quotient familial CAF & MSA"
    * je clique sur "Suivant"

    * je renseigne les infos concernant les données personnelles
    * je clique sur "Suivant"

    * je renseigne les informations du délégué à la protection des données
    * je renseigne les informations du contact métier
    * je renseigne les informations du contact technique

    * je clique sur "Suivant"

    * j'adhère aux conditions générales
    * je clique sur "Soumettre la demande d'habilitation"

    Alors il y a un message de succès contenant "soumise avec succès"
    Et je suis sur la page "Demandes et habilitations"

  Scénario: Je soumets une demande d'habilitation pour le cas d'usage "Gestion RH du secteur public"
    Quand je veux remplir une demande pour "API Particulier" via le formulaire "Gestion RH du secteur public"
    Et que je clique sur "Débuter ma demande"

    * je renseigne les infos de bases du projet
    * je clique sur "Suivant"

    * je remplis "Description du cadre juridique autorisant à traiter les données*" avec "Article 42"
    * je remplis "URL du texte relatif au traitement" avec "https://legifrance.gouv.fr/affichCodeArticle.do?idArticle=LEGIARTI000006430983&cidTexte=LEGITEXT000006070721"
    * je clique sur "Suivant"

    * je clique sur "Suivant"

    * "Identité de l'étudiant" est coché
    * je clique sur "Suivant"


    * je renseigne les infos concernant les données personnelles
    * je clique sur "Suivant"
    * je renseigne les informations du délégué à la protection des données
    * je renseigne les informations du contact technique
    * je renseigne les informations du contact métier

    * je clique sur "Suivant"

    * j'adhère aux conditions générales
    * je clique sur "Soumettre la demande d'habilitation"

    Alors il y a un message de succès contenant "soumise avec succès"
    Et je suis sur la page "Demandes et habilitations"

  Plan du scénario: Je soumets une demande d'habilitation d'un éditeur avec le contact technique déjà renseigné et des scopes modifiables pour un cas d'usage lié au portail famille ou à la tarification QF
    Quand je veux remplir une demande pour "API Particulier" via le formulaire "<Nom du formulaire>" de l'éditeur "<Nom de l'éditeur>"
    Et que je clique sur "Débuter ma demande"

    Et la page contient "Nous avons pré-rempli des informations pour vous aider"

    * je clique sur "Suivant"
    * je clique sur "Suivant"

    * je remplis "URL de la délibération tarifaire" avec "https://mairie.fr/deliberation-tarifaire.pdf"
    * je clique sur "Suivant"

    * je renseigne les infos concernant les données personnelles
    * je clique sur "Suivant"

    * je renseigne les informations du délégué à la protection des données
    * je renseigne les informations du contact métier
    * je clique sur "Suivant"

    * j'adhère aux conditions générales
    * je clique sur "Soumettre la demande d'habilitation"
    Alors il y a un message de succès contenant "soumise avec succès"
    Et je suis sur la page "Demandes et habilitations"

    Exemples:
      | Nom du formulaire   | Nom de l'éditeur          |
      | Diabolo             | Familea                   |
      | City Family         | Mushroom Software         |
      | NFI                 | Nord France Informatique  |
      | Proxima.ENF         | AGEDI                     |
      | FamilyClic          | JCDeveloppement           |
      | Carte Plus          | Carte Plus                |
      | Periscolia          | Periscolia                |
      | Nouvelle Époque     | Nouvelle Epoque Industries |
      | Françoise           | Respublicia                |

   Plan du scénario: Je soumets une demande d'habilitation d'un éditeur avec le contact technique non renseigné et des scopes non modifiables pour un cas d'usage lié au portail famille ou à la tarification QF
    Quand je veux remplir une demande pour "API Particulier" via le formulaire "<Nom du formulaire>" de l'éditeur "<Nom de l'éditeur>"
    Et que je clique sur "Débuter ma demande"

    * je clique sur "Suivant"

    * je remplis "URL de la délibération tarifaire" avec "https://mairie.fr/deliberation-tarifaire.pdf"
    * je clique sur "Suivant"

    * je renseigne les infos concernant les données personnelles
    * je clique sur "Suivant"
    * je clique sur "Suivant"

    * je renseigne les informations du délégué à la protection des données
    * je renseigne les informations du contact technique
    * je renseigne les informations du contact métier

    * je clique sur "Suivant"

    * j'adhère aux conditions générales
    * je clique sur "Soumettre la demande d'habilitation"

    Alors il y a un message de succès contenant "soumise avec succès"
    Et je suis sur la page "Demandes et habilitations"

    Exemples:
      | Nom du formulaire         | Nom de l'éditeur  |
      | Concerto                  | Arpège            |
      | ILE - Kiosque famille     | Technocarte       |
      | Loyfeey                   | Ecorestauration   |
      | Kosmos Education          | Kosmos            |
      | AchetezA                  | AchetezA           |

   Plan du scénario: Je soumets une demande d'habilitation d'un éditeur avec le contact technique non renseigné et des scopes modifiables pour un cas d'usage lié au portail famille ou à la tarification QF
    Quand je veux remplir une demande pour "API Particulier" via le formulaire "<Nom du formulaire>" de l'éditeur "<Nom de l'éditeur>"
    Et que je clique sur "Débuter ma demande"

    * je clique sur "Suivant"
    * je clique sur "Suivant"

    * je remplis "URL de la délibération tarifaire" avec "https://mairie.fr/deliberation-tarifaire.pdf"
    * je clique sur "Suivant"

    * je renseigne les infos concernant les données personnelles
    * je clique sur "Suivant"

    * je renseigne les informations du délégué à la protection des données
    * je renseigne les informations du contact technique
    * je renseigne les informations du contact métier

    * je clique sur "Suivant"

    * j'adhère aux conditions générales
    * je clique sur "Soumettre la demande d'habilitation"

    Alors il y a un message de succès contenant "soumise avec succès"
    Et je suis sur la page "Demandes et habilitations"

    Exemples:
      | Nom du formulaire         | Nom de l'éditeur  |
      | Noethys                   | Noethys           |
      | Res'Agenda                | Res'Agenda        |
      | Manua                     | Clartec SAS       |

  Plan du scénario: Je soumets une demande d'habilitation d'un éditeur avec le contact technique non renseigné et des scopes non modifiables pour un cas d'usage lié au CCAS, où le cadre juridique est déjà renseigné
    Quand je veux remplir une demande pour "API Particulier" via le formulaire "<Nom du formulaire>" de l'éditeur "<Nom de l'éditeur>"
    Et que je clique sur "Débuter ma demande"

    * je clique sur "Suivant"

    * je clique sur "Suivant"

    * je renseigne les infos concernant les données personnelles
    * je clique sur "Suivant"

    * je renseigne les informations du délégué à la protection des données
    * je renseigne les informations du contact technique
    * je renseigne les informations du contact métier

    * je clique sur "Suivant"

    * j'adhère aux conditions générales
    * je clique sur "Soumettre la demande d'habilitation"

    Alors il y a un message de succès contenant "soumise avec succès"
    Et je suis sur la page "Demandes et habilitations"

    Exemples:
      | Nom du formulaire         | Nom de l'éditeur  |
      | Sonate                    | Arpège            |
      | Millésime Action Sociale  | Arche MC2         |

  Plan du scénario: Je soumets une demande d'habilitation d'un éditeur avec le contact technique renseigné et des scopes non modifiables pour un cas d'usage lié au CCAS, où le cadre juridique est déjà renseigné
    Quand je veux remplir une demande pour "API Particulier" via le formulaire "<Nom du formulaire>" de l'éditeur "<Nom de l'éditeur>"
    Et que je clique sur "Débuter ma demande"

    * je clique sur "Suivant"

    * je clique sur "Suivant"

    * je renseigne les infos concernant les données personnelles
    * je clique sur "Suivant"

    * je renseigne les informations du délégué à la protection des données
    * je renseigne les informations du contact métier

    * je clique sur "Suivant"

    * j'adhère aux conditions générales
    * je clique sur "Soumettre la demande d'habilitation"

    Alors il y a un message de succès contenant "soumise avec succès"
    Et je suis sur la page "Demandes et habilitations"

    Exemples:
      | Nom du formulaire         | Nom de l'éditeur  |
      | Paxtel                    | Paxtel            |

  Plan du scénario: Je soumets une demande d'habilitation d'un éditeur avec le contact technique renseigné et des scopes non modifiables pour un cas d'usage lié au portail famille ou à la tarification QF
    Quand je veux remplir une demande pour "API Particulier" via le formulaire "<Nom du formulaire>" de l'éditeur "<Nom de l'éditeur>"
    Et que je clique sur "Débuter ma demande"

    * je clique sur "Suivant"

    * je remplis "URL" avec "https://mairie.fr/deliberation-tarifaire.pdf"
    * je clique sur "Suivant"

    * je renseigne les infos concernant les données personnelles
    * je clique sur "Suivant"

    * je renseigne les informations du délégué à la protection des données
    * je renseigne les informations du contact métier
    * je clique sur "Suivant"

    * j'adhère aux conditions générales
    * je clique sur "Soumettre la demande d'habilitation"

    Alors il y a un message de succès contenant "soumise avec succès"
    Et je suis sur la page "Demandes et habilitations"

    Exemples:
      | Nom du formulaire     | Nom de l'éditeur          |
      | Agora Plus            | Agora Plus                |
      | Cantine de France     | JDéalise                  |
      | Malice                | Amiciel                   |
      | Logiciel Enfance      | 3D Ouest                  |
      | Fluo                  | Cosoluce                  |
      | PourMesDossiers       | Esabora                   |
      | BL Enfance            | Berger-Levrault           |
      | Mairistem             | JVS-Mairistem             |
      | Epéris                | E1OS                      |

 Plan du scénario: Je soumets une demande d'habilitation d'un éditeur avec le contact technique déjà renseigné, sans cas d'usage
    Quand je veux remplir une demande pour "API Particulier" via le formulaire "<Nom du formulaire>" de l'éditeur "<Nom de l'éditeur>"
    Et que je clique sur "Débuter ma demande"

    * je clique sur "Suivant"

    * je remplis "Précisez la nature et les références du texte vous autorisant à traiter les données" avec "Article 42"
    * je remplis "URL" avec "https://mairie.fr/deliberation-tarifaire.pdf"
    * je clique sur "Suivant"

    * je renseigne les infos concernant les données personnelles
    * je clique sur "Suivant"

    * je renseigne les informations du délégué à la protection des données
    * je renseigne les informations du contact technique
    * je renseigne les informations du contact métier
    * je clique sur "Suivant"

    * j'adhère aux conditions générales
    * je clique sur "Soumettre la demande d'habilitation"

    Alors il y a un message de succès contenant "soumise avec succès"
    Et je suis sur la page "Demandes et habilitations"

    Exemples:
      | Nom du formulaire     | Nom de l'éditeur          |
      | Ganesh Education      | Ganesh Education          |
      | DuoNET                | Ars Data                  |


Plan du scénario: Je soumets une demande d'habilitation d'un éditeur dont le contact technique n'est pas renseigné et des scopes non modifiables pour un cas d'usage lié à la tarification des transports
    Quand je veux remplir une demande pour "API Particulier" via le formulaire "<Nom du formulaire>" de l'éditeur "<Nom de l'éditeur>"
    Et que je clique sur "Débuter ma demande"

    Et la page contient "Nous avons pré-rempli des informations pour vous aider"

    * je clique sur "Suivant"

    * je remplis "URL" avec "https://mairie.fr/deliberation-tarifaire.pdf"
    * je clique sur "Suivant"

    * je renseigne les infos concernant les données personnelles
    * je clique sur "Suivant"

    * je renseigne les informations du délégué à la protection des données
    * je renseigne les informations du contact métier
    * je renseigne les informations du contact technique

    * je clique sur "Suivant"
    Et j'adhère aux conditions générales
    * je clique sur "Soumettre la demande d'habilitation"

    Alors il y a un message de succès contenant "soumise avec succès"
    Et je suis sur la page "Demandes et habilitations"

    Exemples:
      | Nom du formulaire   | Nom de l'éditeur          |
      | MaaSify             | Monkey Factory            |

  Plan du scénario: Je soumets une demande d'habilitation d'un éditeur avec le contact technique déjà renseigné et des scopes modifiables pour un cas d'usage lié à la tarification des transports
    Quand je veux remplir une demande pour "API Particulier" via le formulaire "<Nom du formulaire>" de l'éditeur "<Nom de l'éditeur>"
    Et que je clique sur "Débuter ma demande"

    Et la page contient "Nous avons pré-rempli des informations pour vous aider"

    * je clique sur "Suivant"
    * je clique sur "Suivant"

    * je remplis "Indiquez une URL vers la délibération si vous n'avez que ce justificatif à fournir" avec "https://mairie.fr/deliberation-tarifaire.pdf"
    * je clique sur "Suivant"

    * je renseigne les infos concernant les données personnelles
    * je clique sur "Suivant"

    * je renseigne les informations du délégué à la protection des données
    * je renseigne les informations du contact métier
    * je renseigne les informations du contact technique

    * je clique sur "Suivant"
    Et j'adhère aux conditions générales
    * je clique sur "Soumettre la demande d'habilitation"

    Alors il y a un message de succès contenant "soumise avec succès"
    Et je suis sur la page "Demandes et habilitations"

    Exemples:
      | Nom du formulaire   | Nom de l'éditeur          |
      | ICAR                | Coexya                    |

  Plan du scénario: Je soumets une demande d'habilitation d'un éditeur avec le contact technique déjà renseigné et des scopes modifiables pour un cas d'usage lié à la tarification des transports, avec le choix de la modalité
    Sachant que mon organisation a 1 demande d'habilitation "FranceConnect" validée
    Quand je veux remplir une demande pour "API Particulier" via le formulaire "<Nom du formulaire>" de l'éditeur "<Nom de l'éditeur>"
    Et que je clique sur "Débuter ma demande"

    Et la page contient "Nous avons pré-rempli des informations pour vous aider"

    * je sélectionne la première option pour "FranceConnect"
    * je clique sur "Suivant"

    * je clique sur "Suivant"
    * je clique sur "Suivant"

    * je remplis "Indiquez une URL vers la délibération si vous n'avez que ce justificatif à fournir" avec "https://mairie.fr/deliberation-tarifaire.pdf"
    * je clique sur "Suivant"

    * je renseigne les infos concernant les données personnelles
    * je clique sur "Suivant"

    * je renseigne les informations du délégué à la protection des données
    * je renseigne les informations du contact métier
    * je renseigne les informations du contact technique avec un numéro de mobile

    * je clique sur "Suivant"
    Et j'adhère aux conditions générales
    * je clique sur "Soumettre la demande d'habilitation"

    Alors il y a un message de succès contenant "soumise avec succès"
    Et je suis sur la page "Demandes et habilitations"

    Exemples:
      | Nom du formulaire   | Nom de l'éditeur          |
      | Airweb              | Airweb                    |

  Plan du scénario: Je soumets une demande d'habilitation d'un éditeur avec le contact technique déjà renseigné et des scopes modifiables pour un cas d'usage lié aux aides facultatives régionales ou aux aides facultatives départementales
    Quand je veux remplir une demande pour "API Particulier" via le formulaire "<Nom du formulaire>" de l'éditeur "<Nom de l'éditeur>"
    Et que je clique sur "Débuter ma demande"

    Et la page contient "Nous avons pré-rempli des informations pour vous aider"

    * je clique sur "Suivant"
    * je clique sur "Suivant"

    * je remplis "URL de la délibération tarifaire" avec "https://region.fr/deliberation-tarifaire.pdf"
    * je clique sur "Suivant"

    * je renseigne les infos concernant les données personnelles
    * je clique sur "Suivant"

    * je renseigne les informations du délégué à la protection des données
    * je renseigne les informations du contact métier
    * je clique sur "Suivant"

    * j'adhère aux conditions générales
    * je clique sur "Soumettre la demande d'habilitation"
    Alors il y a un message de succès contenant "soumise avec succès"
    Et je suis sur la page "Demandes et habilitations"

    Exemples:
      | Nom du formulaire   | Nom de l'éditeur          |
      | Memberz             | Dialog                    |


Plan du scénario: Je soumets une demande d'habilitation d'un éditeur dont le contact technique n'est pas renseigné et des scopes modifiables pour un cas d'usage lié à la tarification des transports
    Sachant que mon organisation a 1 demande d'habilitation "FranceConnect" validée
    Quand je veux remplir une demande pour "API Particulier" via le formulaire "<Nom du formulaire>" de l'éditeur "<Nom de l'éditeur>"
    Et que je clique sur "Débuter ma demande"

    Et la page contient "Nous avons pré-rempli des informations pour vous aider"

    * je sélectionne la première option pour "FranceConnect"
    * je clique sur "Suivant"

    * je clique sur "Suivant"

    * je clique sur "Suivant"

    * je remplis "URL de la délibération tarifaire" avec "https://mairie.fr/deliberation-tarifaire.pdf"
    * je clique sur "Suivant"

    * je renseigne les infos concernant les données personnelles
    * je clique sur "Suivant"

    * je renseigne les informations du délégué à la protection des données
    * je renseigne les informations du contact métier
    * je renseigne les informations du contact technique avec un numéro de mobile

    * je clique sur "Suivant"
    Et j'adhère aux conditions générales
    * je clique sur "Soumettre la demande d'habilitation"

    Alors il y a un message de succès contenant "soumise avec succès"
    Et je suis sur la page "Demandes et habilitations"

    Exemples:
      | Nom du formulaire   | Nom de l'éditeur          |
      | Keolis              | Keolis                    |

 Plan du scénario: Je soumets une demande d'habilitation d'un éditeur avec le contact technique déjà renseigné et des scopes modifiables pour un cas d'usage lié à la tarification des cantines dans les lycées, où le cadre juridique est déjà renseigné
    Sachant que mon organisation a 1 demande d'habilitation "FranceConnect" validée
    Quand je veux remplir une demande pour "API Particulier" via le formulaire "<Nom du formulaire>" de l'éditeur "<Nom de l'éditeur>"
    Et que je clique sur "Débuter ma demande"

    Et la page contient "Nous avons pré-rempli des informations pour vous aider"

    * je renseigne les infos de bases du projet
    * je clique sur "Suivant"
    * je clique sur "Suivant"

    * je remplis "URL de la délibération tarifaire" avec "https://mairie.fr/deliberation-tarifaire.pdf"
    * je clique sur "Suivant"

    * je sélectionne la première option pour "FranceConnect"
    * je clique sur "Suivant"

    * je renseigne les infos concernant les données personnelles
    * je clique sur "Suivant"

    * je renseigne les informations du délégué à la protection des données
    * je renseigne les informations du contact métier
    * je clique sur "Suivant"

    * j'adhère aux conditions générales
    * je clique sur "Soumettre la demande d'habilitation"
    Alors il y a un message de succès contenant "soumise avec succès"
    Et je suis sur la page "Demandes et habilitations"

    Exemples:
      | Nom du formulaire           | Nom de l'éditeur|
      | Aiden, Tarification cantine | MGDIS           |

  Plan du scénario: Je soumets une demande d'habilitation d'un éditeur avec le contact technique déjà renseigné et des scopes modifiables pour un cas d'usage lié aux aides facultatives
    Quand je veux remplir une demande pour "API Particulier" via le formulaire "<Nom du formulaire>" de l'éditeur "<Nom de l'éditeur>"
    Et que je clique sur "Débuter ma demande"

    Et la page contient "Nous avons pré-rempli des informations pour vous aider"

    * je clique sur "Suivant"
    * je clique sur "Suivant"

    * je remplis "URL du texte relatif au traitement" avec "https://region.fr/deliberation.pdf"
    * je clique sur "Suivant"

    * je renseigne les infos concernant les données personnelles
    * je clique sur "Suivant"

    * je renseigne les informations du délégué à la protection des données
    * je renseigne les informations du contact métier
    * je clique sur "Suivant"

    * j'adhère aux conditions générales
    * je clique sur "Soumettre la demande d'habilitation"
    Alors il y a un message de succès contenant "soumise avec succès"
    Et je suis sur la page "Demandes et habilitations"

    Exemples:
      | Nom du formulaire   | Nom de l'éditeur          |
      | Solis               | Arche MC2                 |

Plan du scénario: Je soumets une demande d'habilitation d'un éditeur avec le contact technique non renseigné et des scopes non modifiables pour un cas d'usage lié à la tarification dans les établissements d'accueil du jeune enfant
    Quand je veux remplir une demande pour "API Particulier" via le formulaire "<Nom du formulaire>" de l'éditeur "<Nom de l'éditeur>"
    Et que je clique sur "Débuter ma demande"

    * je clique sur "Suivant"

    * je remplis "URL" avec "https://mairie.fr/deliberation-tarifaire.pdf"
    * je clique sur "Suivant"

    * je renseigne les infos concernant les données personnelles
    * je clique sur "Suivant"

    * je renseigne les informations du délégué à la protection des données
    * je renseigne les informations du contact technique
    * je renseigne les informations du contact métier

    * je clique sur "Suivant"

    * j'adhère aux conditions générales
    * je clique sur "Soumettre la demande d'habilitation"

    Alors il y a un message de succès contenant "soumise avec succès"
    Et je suis sur la page "Demandes et habilitations"

    Exemples:
      | Nom du formulaire         | Nom de l'éditeur  |
      | Concerto Petite enfance   | Arpège            |
      | Axel petite enfance       | Teamnet           |
      | Manua Petite enfance      | Clartec SAS       |

Plan du scénario: Je soumets une demande d'habilitation d'un éditeur fc_certified avec le contact technique déjà renseigné et des scopes non modifiables pour un cas d'usage lié à la tarification dans les établissements d'accueil du jeune enfant
    Quand je veux remplir une demande pour "API Particulier" via le formulaire "<Nom du formulaire>" de l'éditeur "<Nom de l'éditeur>"
    Et que je clique sur "Débuter ma demande"

    Et la page contient "Nous avons pré-rempli des informations pour vous aider"

    * je clique sur "Suivant"

    * je clique sur "Suivant"

    * je remplis "URL" avec "https://mairie.fr/deliberation-tarifaire.pdf"
    * je clique sur "Suivant"

    * je renseigne les infos concernant les données personnelles
    * je clique sur "Suivant"

    * je renseigne les informations du délégué à la protection des données
    * je renseigne le numéro de téléphone mobile du contact technique
    * je renseigne les informations du contact métier
    * je clique sur "Suivant"

    * j'adhère aux conditions générales
    * je clique sur "Soumettre la demande d'habilitation"
    Alors il y a un message de succès contenant "soumise avec succès"
    Et je suis sur la page "Demandes et habilitations"

    Exemples:
      | Nom du formulaire               | Nom de l'éditeur  |
      | iNoé \| Malice Petite enfance   | Aiga              |

Plan du scénario: Je soumets une demande d’habilitation d’un éditeur avec le contact technique déjà renseigné et des scopes non modifiables pour un cas d’usage lié à la tarification dans les établissements d’accueil du jeune enfant
    Quand je veux remplir une demande pour "API Particulier" via le formulaire "<Nom du formulaire>" de l'éditeur "<Nom de l'éditeur>"
    Et que je clique sur "Débuter ma demande"

    Et la page contient "Nous avons pré-rempli des informations pour vous aider"

    * je clique sur "Suivant"

    * je remplis "URL" avec "https://mairie.fr/deliberation-tarifaire.pdf"
    * je clique sur "Suivant"

    * je renseigne les infos concernant les données personnelles
    * je clique sur "Suivant"

    * je renseigne les informations du délégué à la protection des données
    * je renseigne les informations du contact métier
    * je clique sur "Suivant"

    * j'adhère aux conditions générales
    * je clique sur "Soumettre la demande d'habilitation"
    Alors il y a un message de succès contenant "soumise avec succès"
    Et je suis sur la page "Demandes et habilitations"

    Exemples:
      | Nom du formulaire       | Nom de l'éditeur |
      | Gertrude                | Studio 1247      |
      | Hoptis Petite enfance   | Hoptis Software  |

  Plan du scénario: Je soumets une demande d'habilitation d'un éditeur fc_certified avec le contact technique non renseigné, des scopes non modifiables et la modalité en première étape
    Quand je veux remplir une demande pour "API Particulier" via le formulaire "<Nom du formulaire>" de l'éditeur "<Nom de l'éditeur>"
    Et que je clique sur "Débuter ma demande"

    * je clique sur "Suivant"

    * je clique sur "Suivant"

    * je remplis "URL de la délibération tarifaire" avec "https://mairie.fr/deliberation-tarifaire.pdf"
    * je clique sur "Suivant"

    * je renseigne les infos concernant les données personnelles
    * je clique sur "Suivant"

    * je renseigne les informations du délégué à la protection des données
    * je renseigne les informations du contact technique avec un numéro de mobile
    * je renseigne les informations du contact métier

    * je clique sur "Suivant"

    * j'adhère aux conditions générales
    * je clique sur "Soumettre la demande d'habilitation"

    Alors il y a un message de succès contenant "soumise avec succès"
    Et je suis sur la page "Demandes et habilitations"

    Exemples:
      | Nom du formulaire | Nom de l'éditeur |
      | Publik Famille    | Entr'ouvert      |
      | Civil Enfance     | Ciril GROUP      |

  Plan du scénario: Je soumets une demande d'habilitation d'un éditeur fc_certified avec le contact technique déjà renseigné, des scopes non modifiables et la modalité en première étape
    Quand je veux remplir une demande pour "API Particulier" via le formulaire "<Nom du formulaire>" de l'éditeur "<Nom de l'éditeur>"
    Et que je clique sur "Débuter ma demande"

    * je clique sur "Suivant"

    * je clique sur "Suivant"

    * je remplis "URL" avec "https://mairie.fr/deliberation-tarifaire.pdf"
    * je clique sur "Suivant"

    * je renseigne les infos concernant les données personnelles
    * je clique sur "Suivant"

    * je renseigne les informations du délégué à la protection des données
    * je renseigne le numéro de téléphone mobile du contact technique
    * je renseigne les informations du contact métier

    * je clique sur "Suivant"

    * j'adhère aux conditions générales
    * je clique sur "Soumettre la demande d'habilitation"

    Alors il y a un message de succès contenant "soumise avec succès"
    Et je suis sur la page "Demandes et habilitations"

    Exemples:
      | Nom du formulaire | Nom de l'éditeur |
      | MyPérischool      | Waigeo           |
      | iNoé              | Aiga             |

  Plan du scénario: Je soumets une demande d'habilitation d'un éditeur fc_certified avec le contact technique déjà renseigné, des scopes modifiables et la modalité en première étape
    Quand je veux remplir une demande pour "API Particulier" via le formulaire "<Nom du formulaire>" de l'éditeur "<Nom de l'éditeur>"
    Et que je clique sur "Débuter ma demande"

    Et la page contient "Nous avons pré-rempli des informations pour vous aider"

    * je clique sur "Suivant"

    * je clique sur "Suivant"

    * je clique sur "Suivant"

    * je remplis "URL de la délibération tarifaire" avec "https://mairie.fr/deliberation-tarifaire.pdf"
    * je clique sur "Suivant"

    * je renseigne les infos concernant les données personnelles
    * je clique sur "Suivant"

    * je renseigne les informations du délégué à la protection des données
    * je renseigne le numéro de téléphone mobile du contact technique
    * je renseigne les informations du contact métier

    * je clique sur "Suivant"

    * j'adhère aux conditions générales
    * je clique sur "Soumettre la demande d'habilitation"

    Alors il y a un message de succès contenant "soumise avec succès"
    Et je suis sur la page "Demandes et habilitations"

    Exemples:
      | Nom du formulaire  | Nom de l'éditeur |
      | Ykidz              | Ypok             |
      | CapDemat Evolution | CapDemat         |

  Plan du scénario: La modalité FranceConnect est cochée par défaut pour un cas d'usage FranceConnect obligatoire
    Quand je veux remplir une demande pour "API Particulier" via le formulaire "<Nom du formulaire>"
    Et que je clique sur "Débuter ma demande"
    Alors "Via FranceConnect" est coché et non modifiable

    Exemples:
      | Nom du formulaire                         |
      | Tarification du stationnement résidentiel |

  Plan du scénario: Je ne peux pas soumettre une demande FranceConnect obligatoire si je n'ai pas d'habilitation FranceConnect
    Quand je veux remplir une demande pour "API Particulier" via le formulaire "<Nom du formulaire>"
    Et que je clique sur "Débuter ma demande"
    Alors la page contient "Demander une habilitation FranceConnect"
    Et je clique sur "Suivant"
    Alors il y a un message d'erreur contenant "L'habilitation FranceConnect doit être rempli(e)"

    Exemples:
      | Nom du formulaire                         |
      | Tarification du stationnement résidentiel |

  Plan du scénario: Je soumets une demande d'habilitation pour un cas d'usage FranceConnect obligatoire
    Sachant que mon organisation a 1 demande d'habilitation "FranceConnect" validée
    Quand je veux remplir une demande pour "API Particulier" via le formulaire "<Nom du formulaire>"
    Et que je clique sur "Débuter ma demande"
    * je clique sur "Suivant"

    * je renseigne les infos de bases du projet
    * je clique sur "Suivant"

    * je remplis "Description du cadre juridique autorisant à traiter les données*" avec "Article 42"
    * je remplis "Indiquez une URL vers la délibération" avec "https://legifrance.gouv.fr/affichCodeArticle.do?idArticle=LEGIARTI000006430983&cidTexte=LEGITEXT000006070721"
    * je clique sur "Suivant"

    * je clique sur "Suivant"

    * je renseigne les infos concernant les données personnelles
    * je clique sur "Suivant"

    * je renseigne les informations du délégué à la protection des données
    * je renseigne les informations du contact technique
    * je renseigne les informations du contact métier

    * je clique sur "Suivant"

    * j'adhère aux conditions générales
    * je clique sur "Soumettre"
    Alors il y a un message de succès contenant "soumise avec succès"

    Exemples:
      | Nom du formulaire                         |
      | Tarification du stationnement résidentiel |

  Scénario: Le formulaire Françoise ne pré-coche que le quotient familial
    Quand je veux remplir une demande pour "API Particulier" via le formulaire "Françoise" de l'éditeur "Respublicia"
    Et que je clique sur "Débuter ma demande"
    Et que je clique sur "Suivant"
    Alors les données proposées sont dans les états suivants :
      | cnaf_quotient_familial | cochée et non modifiable |
      | cnaf_allocataires      | décochée                 |
      | cnaf_adresse           | décochée                 |
      | cnaf_enfants           | décochée                 |

  Scénario: Je soumets une demande d’habilitation avec le formulaire Françoise CCAS, dont aucune donnée n’est pré-cochée
    Quand je veux remplir une demande pour "API Particulier" via le formulaire "Françoise CCAS" de l'éditeur "Respublicia"
    Et que je clique sur "Débuter ma demande"
    Et que je clique sur "Suivant"
    Alors les données proposées sont dans les états suivants :
      | cnaf_quotient_familial              | décochée |
      | cnaf_allocataires                   | décochée |
      | cnaf_enfants                        | décochée |
      | cnaf_adresse                        | décochée |
      | revenu_solidarite_active            | décochée |
      | revenu_solidarite_active_majoration | décochée |
      | cnav_foyer_rsa_beneficiaires        | décochée |
      | cnav_foyer_rsa_personnes_a_charge   | décochée |
      | prime_activite                      | décochée |
      | prime_activite_majoration           | décochée |
      | allocation_soutien_familial         | décochée |
      | allocation_adulte_handicape         | décochée |
      | cnav_allocation_enfant_handicape    | décochée |
      | cnav_allocation_rentree_scolaire    | décochée |
      | complementaire_sante_solidaire      | décochée |

    * je coche "Statut RSA"
    * je clique sur "Suivant"

    * je clique sur "Suivant"

    * je renseigne les infos concernant les données personnelles
    * je clique sur "Suivant"

    * je renseigne les informations du délégué à la protection des données
    * je renseigne les informations du contact métier
    * je clique sur "Suivant"

    * j'adhère aux conditions générales
    * je clique sur "Soumettre la demande d'habilitation"

    Alors il y a un message de succès contenant "soumise avec succès"
    Et je suis sur la page "Demandes et habilitations"

  Scénario: Je soumets une demande d’habilitation avec le formulaire Admitio, dont les données CNOUS sont pré-cochées et décochables
    Quand je veux remplir une demande pour "API Particulier" via le formulaire "Admitio" de l'éditeur "Devolis"
    Et que je clique sur "Débuter ma demande"
    Et que je clique sur "Suivant"
    Alors les données proposées sont dans les états suivants :
      | cnous_statut_boursier | cochée |
      | cnous_echelon_bourse  | cochée |
      | cnous_identite        | cochée |

    * je clique sur "Suivant"

    * je remplis "URL" avec "https://etablissement.fr/texte.pdf"
    * je clique sur "Suivant"

    * je renseigne les infos concernant les données personnelles
    * je clique sur "Suivant"

    * je renseigne les informations du délégué à la protection des données
    * je renseigne les informations du contact métier
    * je clique sur "Suivant"

    * j'adhère aux conditions générales
    * je clique sur "Soumettre la demande d'habilitation"

    Alors il y a un message de succès contenant "soumise avec succès"
    Et je suis sur la page "Demandes et habilitations"

  Scénario: Je soumets une demande d’habilitation avec le formulaire Pegase, sans donnée pré-cochée et avec FranceConnect au choix
    Sachant que mon organisation a 1 demande d'habilitation "FranceConnect" validée
    Quand je veux remplir une demande pour "API Particulier" via le formulaire "Pegase" de l'éditeur "Nexpublica"
    Et que je clique sur "Débuter ma demande"

    Alors "Via un jeton d'accès, accompagné des paramètres usagers." est coché
    * je coche "Via FranceConnect"
    * je sélectionne la première option pour "FranceConnect"
    * je clique sur "Suivant"

    * je clique sur "Suivant"

    Alors les données proposées sont dans les états suivants :
      | cnaf_quotient_familial           | décochée |
      | cnaf_adresse                     | décochée                 |
      | cnaf_allocataires                | décochée                 |
      | cnaf_enfants                     | décochée                 |
      | pole_emploi_identite             | décochée |
      | pole_emploi_adresse              | décochée |
      | mesri_identite                   | décochée |
      | mesri_admissions                 | décochée |
      | mesri_admission_inscrit          | décochée |
      | mesri_admission_commune_etudes   | décochée |
      | cnous_statut_boursier            | décochée |
      | cnous_echelon_bourse             | décochée |
      | revenu_solidarite_active         | décochée |
      | complementaire_sante_solidaire   | décochée |
      | men_statut_scolarite             | décochée |
      | men_statut_etablissement         | décochée |
      | allocation_adulte_handicape      | décochée |
      | pole_emploi_paiements            | décochée |
      | cnav_allocation_enfant_handicape | décochée |

    * je coche "Quotient familial CAF & MSA"
    * je clique sur "Suivant"

    * je remplis "Indiquez une URL vers la délibération si vous n'avez que ce justificatif à fournir" avec "https://mairie.fr/deliberation-tarifaire.pdf"
    * je clique sur "Suivant"

    * je renseigne les infos concernant les données personnelles
    * je clique sur "Suivant"

    * je renseigne les informations du délégué à la protection des données
    * je renseigne les informations du contact métier
    * je renseigne les informations du contact technique
    * je clique sur "Suivant"

    * j'adhère aux conditions générales
    * je clique sur "Soumettre la demande d'habilitation"

    Alors il y a un message de succès contenant "soumise avec succès"
    Et je suis sur la page "Demandes et habilitations"
