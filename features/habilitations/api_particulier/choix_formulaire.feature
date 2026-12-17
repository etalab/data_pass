# language: fr

@javascript
Fonctionnalité: Choix du type de formulalire pour API Particulier
  Le choix s'effectue à l'aide d'un arbre de décision en plusieurs étapes, spécifique à API
  Particulier

  Contexte:
    Sachant que je suis un demandeur
    Et que je me connecte

  Scénario: Je choisis mon équipe de développeurs
    Quand je démarre une nouvelle demande d'habilitation "API Particulier"
    Et que je choisis "Vos développeurs"
    Alors je vois au moins 10 tuiles
    Et je vois 1 tuile "Tarification sociale des services municipaux à l’enfance"
    Et je vois 1 tuile "Aides facultatives régionales"
    Et je vois 1 tuile "Aides facultatives départementales"
    Et je vois 1 tuile "Tarification cantine lycées"
    Et je vois 1 tuile "Tarification cantine collèges"
    Et je vois au moins 1 tuile "Aides sociales des CCAS"
    Et je vois 1 tuile "Aides sociales des CCAS dont aides facultatives"
    Et je vois 1 tuile "Tarification des transports"
    Et je vois 1 tuile "Gestion RH du secteur public"
    Et je vois 1 tuile "Demande libre"

  Scénario: Je choisis un éditeur ayant des formulaires
    Quand je démarre une nouvelle demande d'habilitation "API Particulier"
    Et que je choisis "Votre éditeur"
    Et que je clique sur "E"
    Et que je choisis "Entr'ouvert"
    Alors je vois 2 tuiles
    Et je vois 1 tuile "Publik Famille petite enfance"

  Scénario: Je choisis un éditeur ayant un formulaire de tarification enfance et un formulaire petite enfance
    Quand je démarre une nouvelle demande d'habilitation "API Particulier"
    Et que je choisis "Votre éditeur"
    Et que je clique sur "C"
    Et que je choisis "Clartec SAS"
    Alors je vois 2 tuiles
    Et je vois 1 tuile "Manua Petite enfance"

  Scénario: Je choisis Respublicia, qui a un formulaire de tarification enfance et un formulaire petite enfance
    Quand je démarre une nouvelle demande d'habilitation "API Particulier"
    Et que je choisis "Votre éditeur"
    Et que je clique sur "R"
    Et que je choisis "Respublicia"
    Alors je vois 2 tuiles
    Et je vois 1 tuile "Françoise Petite enfance"

  Plan du scénario: Je choisis un éditeur n’ayant qu’un formulaire
    Quand je démarre une nouvelle demande d'habilitation "API Particulier"
    Et que je choisis "Votre éditeur"
    Et que je clique sur "<Initiale>"
    Et que je choisis "<Nom de l'éditeur>"
    Alors je vois 1 tuiles
    Et je vois 1 tuile "<Nom du formulaire>"
    Et la page contient "<Description>"

    Exemples:
      | Initiale | Nom de l'éditeur | Nom du formulaire | Description                                                        |
      | N        | Nexpublica       | Pegase            | Tarification des transports                                        |
      | D        | Devolis          | Admitio           | Gestion de la vie étudiante                                        |
      | J        | JDM Apps         | Hugo              | Tarification PSU dans les établissements d’accueil du jeune enfant |
      | L        | LMID Solutions   | Territolia        | Tarification sur Quotient Familial des prestations                 |
      | A        | APIDEV           | Millibase         | Tarification PSU dans les établissements d’accueil du jeune enfant |

  Scénario: Je choisis un éditeur inconnu de API Particulier
    Quand je démarre une nouvelle demande d'habilitation "API Particulier"
    Et que je choisis "Votre éditeur"
    Et que je clique sur "Aucun de ces éditeurs"
    Alors la page contient "Vous êtes éligible mais votre éditeur ne semble pas utiliser l'API Particulier"

  Scénario: Je choisis ni équipe technique ni éditeur
    Quand je démarre une nouvelle demande d'habilitation "API Particulier"
    Et que je choisis "Ni équipe technique, ni éditeur"
    Alors la page contient "Vous êtes éligible mais n'avez pas les prérequis techniques"
