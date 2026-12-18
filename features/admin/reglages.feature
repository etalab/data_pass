# language: fr

Fonctionnalité: Réglages de l’application
  En tant qu'administrateur
  Je veux changer un réglage depuis l’espace administrateur
  Pour ne pas dépendre de la console ni d’un déploiement, en laissant une trace

  Règle: Un administrateur lit et change les réglages, un à la fois

    Contexte:
      Étant donné que je suis un administrateur
      Et que je me connecte

    Scénario: Un administrateur voit chaque réglage et la source de sa valeur
      Étant donné que le réglage "insee_calls_per_minute" vaut "100" en base de données
      Quand je me rends sur le module "Réglages" de l'espace administrateur
      Alors le réglage "Appels INSEE par minute" affiche "100"
      Et le réglage "Appels INSEE par minute" affiche "Surchargé"
      Et le réglage "Taille d’un lot de rafraîchissement INSEE" n’affiche pas "Surchargé"

    Scénario: Un administrateur modifie un réglage en donnant sa raison
      Quand je me rends sur le module "Réglages" de l'espace administrateur
      Et que je clique sur "Modifier" pour le réglage "Appels INSEE par minute"
      Et que je remplis "Nouvelle valeur" avec "100"
      Et que je remplis "Raison du changement" avec "Quota abaissé par l’INSEE"
      Et que je clique sur "Enregistrer le réglage"
      Alors il y a un message de succès contenant "Appels INSEE par minute"
      Et le réglage "Appels INSEE par minute" affiche "100"
      Et le réglage "Appels INSEE par minute" affiche "Surchargé"
      Et le réglage "Appels INSEE par minute" affiche "admin@gouv.fr"

    Scénario: Le journal d’un réglage dit qui l’a changé et pourquoi
      Quand je me rends sur le module "Réglages" de l'espace administrateur
      Et que je clique sur "Modifier" pour le réglage "Appels INSEE par minute"
      Et que je remplis "Nouvelle valeur" avec "100"
      Et que je remplis "Raison du changement" avec "Quota abaissé par l’INSEE"
      Et que je clique sur "Enregistrer le réglage"
      Et que je clique sur "Modifier" pour le réglage "Appels INSEE par minute"
      Alors la page contient "Derniers changements"
      Et la page contient "Quota abaissé par l’INSEE"
      Et la page contient "admin@gouv.fr"

    Scénario: Un changement sans raison est refusé
      Quand je me rends sur le module "Réglages" de l'espace administrateur
      Et que je clique sur "Modifier" pour le réglage "Appels INSEE par minute"
      Et que je remplis "Nouvelle valeur" avec "100"
      Et que je clique sur "Enregistrer le réglage"
      Alors la page contient "Raison du changement doit être renseignée"

    Scénario: Une valeur que le réglage ne sait pas lire est refusée
      Quand je me rends sur le module "Réglages" de l'espace administrateur
      Et que je clique sur "Modifier" pour le réglage "Appels INSEE par minute"
      Et que je remplis "Nouvelle valeur" avec "beaucoup"
      Et que je remplis "Raison du changement" avec "Essai"
      Et que je clique sur "Enregistrer le réglage"
      Alors la page contient "Nouvelle valeur doit être un nombre entier supérieur à zéro"

    Scénario: Un administrateur ouvre une fonctionnalité par un interrupteur
      Quand je me rends sur le module "Réglages" de l'espace administrateur
      Et que je clique sur "Modifier" pour le réglage "Registre du portefeuille européen"
      Et que je choisis "Activé"
      Et que je remplis "Raison du changement" avec "Ouverture du registre"
      Et que je clique sur "Enregistrer le réglage"
      Alors le réglage "Registre du portefeuille européen" affiche "Activé"

    Scénario: Un secret remplacé ne montre que son début
      Quand je me rends sur le module "Réglages" de l'espace administrateur
      Et que je clique sur "Modifier" pour le réglage "Clé d’API Brevo"
      Et que je remplis "Nouvelle valeur" avec "xkeysib-0123456789abcdef"
      Et que je remplis "Raison du changement" avec "Rotation de la clé"
      Et que je clique sur "Enregistrer le réglage"
      Alors le réglage "Clé d’API Brevo" affiche "xkey…"
      Et la page ne contient pas "xkeysib-0123456789abcdef"

    Scénario: Un administrateur retire une surcharge pour revenir à la valeur héritée
      Étant donné que le réglage "insee_calls_per_minute" vaut "100" en base de données
      Quand je me rends sur le module "Réglages" de l'espace administrateur
      Et que je clique sur "Modifier" pour le réglage "Appels INSEE par minute"
      Et que je clique sur "Retirer la surcharge"
      Et que je remplis "Raison du changement" avec "Fin de l’incident"
      Et que je clique sur "Retirer la surcharge"
      Alors il y a un message de succès contenant "Appels INSEE par minute"
      Et le réglage "Appels INSEE par minute" affiche "250"
      Et le réglage "Appels INSEE par minute" n’affiche pas "Surchargé"

    Scénario: Un réglage réservé à la console ne se modifie pas ici
      Quand je me rends sur le module "Réglages" de l'espace administrateur
      Alors le réglage "Vérification de signature des jetons ProConnect" affiche "Modifiable en console uniquement"
      Et le réglage "Vérification de signature des jetons ProConnect" ne propose pas "Modifier"

  Règle: Un non-administrateur n’a pas accès aux réglages

    Scénario: Un utilisateur non-admin ne peut pas accéder aux réglages
      Sachant que je suis un demandeur
      Et que je me connecte
      Quand je me rends sur le chemin "/admin/reglages"
      Alors il y a un message d'erreur contenant "n'avez pas le droit"
