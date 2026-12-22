# language: fr

@decisions_ouvertes
Fonctionnalité: Inscription d’une organisation au registre wallet
  Le vérificateur inscrit une organisation dont tous les points d’identité sont conformes,
  pour que son enregistrement soit prêt à être publié.

  Contexte:
    Sachant que l’organisation "LOCAVÉLO" a soumis une demande au registre wallet le "12/10/2026"
    Et que les décisions du vérificateur du registre wallet sont ouvertes
    Et que je suis un vérificateur du registre wallet
    Et que je me connecte

  Scénario: « Inscrire » reste désactivé tant qu’un point n’est pas conforme (CA1)
    Sachant que tous les points d’identité de la demande au registre de "LOCAVÉLO" sont conformes sauf "Site internet"
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Alors le bouton « Inscrire l’organisation » est désactivé
    Et la décision indique "Pour inscrire l’organisation, ce point doit d’abord être conforme : Site internet : à vérifier"

  @AvecCourriels
  Scénario: Le vérificateur inscrit une organisation dont tous les points sont conformes (CA2, CA4)
    Sachant que tous les points d’identité de la demande au registre de "LOCAVÉLO" sont conformes
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Et que je confirme l’inscription de l’organisation
    Alors il y a un message de succès contenant "Organisation inscrite au registre"
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Alors l’en-tête de la demande contient "Inscrit"
    Et l’en-tête de la demande contient "A donné lieu à l’enregistrement E"
    Et l’onglet « Vérification » affiche "Organisation inscrite : les contrôles ne sont plus modifiables."
    Et aucun contrôle n’est modifiable
    Et l’historique de la demande contient "DUPONT Jean a inscrit l’organisation au registre."
    Et un email est envoyé contenant "L’organisation LOCAVÉLO est inscrite au registre des parties utilisatrices du portefeuille européen"
    Et un email est envoyé contenant "Vos coordonnées ne sont pas publiées."

  Scénario: Une inscription forcée alors qu’un point reste à vérifier est refusée (RG1)
    Sachant que tous les points d’identité de la demande au registre de "LOCAVÉLO" sont conformes
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Et que le point "Site internet" de la demande au registre de "LOCAVÉLO" est classé non conforme par un autre vérificateur
    Et que je confirme l’inscription de l’organisation
    Alors il y a un message d'erreur contenant "L’organisation n’a pas été inscrite"
    Et la demande au registre de "LOCAVÉLO" est toujours en cours de vérification

  Scénario: Un vérificateur qui a perdu son rôle n’inscrit pas l’organisation (RG6)
    Sachant que tous les points d’identité de la demande au registre de "LOCAVÉLO" sont conformes
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Et que mon rôle de vérificateur est retiré
    Et que je confirme l’inscription de l’organisation
    Alors il y a un message d'erreur contenant "Vous n'avez pas le droit d'accéder à cette page"
    Et la demande au registre de "LOCAVÉLO" est toujours en cours de vérification

  @javascript
  Scénario: Le dernier point conforme active « Inscrire », sans recharger la page (RG1)
    Sachant que tous les points d’identité de la demande au registre de "LOCAVÉLO" sont conformes sauf "Code pays"
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Et que j’ouvre l’onglet « Vérification »
    Et que je classe le point "Code pays" « Conforme »
    Alors le bouton « Inscrire l’organisation » est actif

  @javascript
  Scénario: Annuler la fenêtre ne change rien et rend le focus au bouton (CA3, CA5)
    Sachant que tous les points d’identité de la demande au registre de "LOCAVÉLO" sont conformes
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Et que j’ouvre l’onglet « Vérification »
    Et que j’ouvre la fenêtre « Inscrire l’organisation »
    Alors la fenêtre « Inscrire l’organisation au registre ? » est ouverte et a le focus
    Quand j’annule la fenêtre
    Alors le focus est sur le bouton « Inscrire l’organisation »
    Et la demande au registre de "LOCAVÉLO" est toujours en cours de vérification

  Scénario: « Décider » est en haut de la page, à côté du titre (DPP-470)
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Alors l’en-tête de la demande propose le bouton « Décider »

  Scénario: « Décider » disparaît une fois l’organisation inscrite (DPP-470)
    Sachant que la demande au registre de "LOCAVÉLO" a été inscrite
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Alors la page ne contient pas "Décider"
