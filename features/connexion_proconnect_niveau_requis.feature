# language: fr

Fonctionnalité: Connexion ProConnect : identité vérifiée et double authentification obligatoires
  En tant qu’agent qui se connecte avec ProConnect, je dois avoir une identité vérifiée et avoir
  validé une double authentification, quel que soit mon fournisseur d’identité.

  Contexte:
    Sachant que je suis un demandeur

  Plan du scénario: Connexion au niveau requis
    Quand je me connecte via ProConnect avec l'identité "Renater" au niveau "<niveau>"
    Alors je suis sur la page "Votre organisation de rattachement"

    Exemples:
      | niveau     |
      | eidas1-mfa |
      | eidas2     |
      | eidas3     |

  Plan du scénario: Connexion refusée sous le niveau requis
    Quand je me connecte via ProConnect avec l'identité "Renater" au niveau "<niveau>"
    Alors il y a un message d'erreur contenant "La connexion avec ProConnect n’a pas abouti"
    Et il y a un message d'erreur contenant "l’identification avec FranceConnect"
    Et la page contient "S’identifier avec ProConnect"

    Exemples:
      | niveau     |
      | eidas0-mfa |
      | eidas1     |

  Scénario: Un usager refusé retrouve ses demandes une fois son identité vérifiée
    Sachant que j'ai 1 demande d'habilitation "API Entreprise" en brouillon
    Quand je me connecte via ProConnect avec l'identité "MonComptePro" au niveau "eidas0-mfa"
    Alors je suis sur la page de connexion
    Quand je me connecte via ProConnect avec l'identité "MonComptePro" au niveau "eidas1-mfa"
    Et que je me rends sur mon tableau de bord
    Alors la page contient "API Entreprise"
