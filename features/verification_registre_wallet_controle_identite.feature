# language: fr

Fonctionnalité: Contrôle à la main des points d’identité d’une demande au registre wallet
  Le vérificateur dit, pour chaque point d’identité, s’il est conforme ou non, avec un motif,
  pour fonder sa décision sur un contrôle point par point.

  Contexte:
    Sachant que l’organisation "LOCAVÉLO" a soumis une demande au registre wallet le "12/10/2026"
    Et que je suis un vérificateur du registre wallet
    Et que je me connecte

  Scénario: Tous les points contrôlés en V1 arrivent à vérifier, chacun avec la source de sa valeur (CA7)
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Alors les onglets de la demande sont "Demande, Vérification, Historique"
    Et l’onglet « Vérification » liste les points "Nom officiel, Nom du service, Identifiant (SIREN), Adresse d’établissement, Site internet, Code pays, Organisme du secteur public, Habilitation"
    Et l’onglet « Vérification » indique pour chaque point « Annexe I, point » suivi de "1, 2, 3, 4, 5, 6, 11, 12"
    Et tous les points sont « À vérifier »
    Et le bilan des contrôles indique "0 conforme, 0 non conforme, 8 à vérifier"
    Et les points portent les badges de source suivants :
      | Point                       | Source                                 |
      | Nom officiel                | Sirene                                 |
      | Nom du service              | Déclaré, avec justificatif             |
      | Identifiant (SIREN)         | Sirene                                 |
      | Adresse d’établissement     | Sirene                                 |
      | Site internet               | Déclaré par le demandeur               |
      | Code pays                   | Fixé par le registre                   |
      | Organisme du secteur public | Liste du secteur public de ProConnect  |
      | Habilitation                | Fixé par le registre                   |

  Scénario: Le vérificateur classe le site conforme (CA1)
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Et que je classe le point "Site internet" « Conforme »
    Alors le point "Site internet" est « Conforme »
    Et le point "Site internet" affiche "Résultat fixé par"
    Et le point "Site internet" affiche "DUPONT Jean"
    Et le bilan des contrôles indique "1 conforme, 0 non conforme, 7 à vérifier"
    Et l’historique de la demande contient "DUPONT Jean a classé le point « Site internet » conforme."

  Scénario: Un point non conforme exige un motif (CA2)
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Et que je classe le point "Nom officiel" « Non conforme » avec le motif ""
    Alors il y a un message d'erreur contenant "Indiquez le motif de non-conformité"
    Et le point "Nom officiel" est « À vérifier »
    Et le bilan des contrôles indique "0 conforme, 0 non conforme, 8 à vérifier"

  Scénario: Un point non conforme garde son motif
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Et que je classe le point "Nom officiel" « Non conforme » avec le motif "Le nom ne correspond pas à l’Annuaire des entreprises."
    Alors le point "Nom officiel" est « Non conforme »
    Et le point "Nom officiel" affiche "Le nom ne correspond pas à l’Annuaire des entreprises."
    Et le bilan des contrôles indique "0 conforme, 1 non conforme, 7 à vérifier"

  Scénario: Le vérificateur change d’avis tant qu’il n’a pas décidé, et l’historique garde chaque choix (RG6)
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Et que je classe le point "Nom officiel" « Non conforme » avec le motif "Nom différent de l’Annuaire."
    Et que je classe le point "Nom officiel" « Conforme »
    Alors le point "Nom officiel" est « Conforme »
    Et le bilan des contrôles indique "1 conforme, 0 non conforme, 7 à vérifier"
    Et l’historique de la demande contient "DUPONT Jean a classé le point « Nom officiel » non conforme."
    Et l’historique de la demande contient "DUPONT Jean a classé le point « Nom officiel » conforme."

  Scénario: Un choix fait depuis une page dont la valeur a changé entre-temps est refusé
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Et que je choisis l’étape "Site internet" dans le menu
    Et que le demandeur de "LOCAVÉLO" a resoumis sa demande avec le site "https://jamais-vu.example.fr"
    Et que je classe le point "Site internet" « Conforme »
    Alors le point "Site internet" est « À vérifier »
    Et le point "Site internet" affiche "https://jamais-vu.example.fr"
    Et le point "Site internet" affiche "La demande a changé depuis l’affichage de cette page."
    Et le bilan des contrôles indique "0 conforme, 0 non conforme, 8 à vérifier"

  Scénario: Le nom du service accompagné d’une pièce montre la pièce, et reste à vérifier (CA3)
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Alors le point "Nom du service" affiche "Pièce justificative"
    Et le point "Nom du service" contient un lien "dummy.pdf" qui s’ouvre dans un nouvel onglet
    Et le point "Nom du service" affiche "Ouvrez la pièce : elle doit venir de l’organisation ou d’une source officielle"
    Et le point "Nom du service" est « À vérifier »

  Scénario: Un nom de service trouvé dans Sirene porte son badge et reste à vérifier (CA10)
    Sachant que le service de la demande au registre de "LOCAVÉLO" s’appelle "Locavélo"
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Alors le point "Nom du service" porte le badge de source "Trouvé dans Sirene"
    Et le point "Nom du service" est « À vérifier »

  Scénario: Le nom officiel renvoie à la fiche de l’organisation sur l’Annuaire des entreprises (CA8)
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Alors le point "Nom officiel" contient un lien "Fiche de l’organisation sur l’Annuaire des entreprises" qui s’ouvre dans un nouvel onglet
    Et le lien "Fiche de l’organisation sur l’Annuaire des entreprises" du point "Nom officiel" mène à la fiche du SIREN de "LOCAVÉLO"

  Scénario: Après une décision, les contrôles ne sont plus modifiables (CA4)
    Sachant que la demande au registre de "LOCAVÉLO" est inscrite
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Alors l’onglet « Vérification » affiche "Organisation inscrite : les contrôles ne sont plus modifiables."
    Et aucun contrôle n’est modifiable

  @javascript
  Scénario: Sur une demande déjà décidée, l’étape « Décision » renvoie vers les demandes à vérifier
    Sachant que la demande au registre de "LOCAVÉLO" est inscrite
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Et que j’ouvre l’onglet « Vérification »
    Et que je choisis l’étape "Décision" dans le menu
    Alors l’étape « Décision » affiche "Revenir aux demandes à vérifier"

  Scénario: Un vérificateur qui a perdu son rôle ne classe plus de point (RG7)
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Et que je choisis l’étape "Site internet" dans le menu
    Et que mon rôle de vérificateur est retiré
    Et que je classe le point "Site internet" « Conforme »
    Alors il y a un message d'erreur contenant "Vous n'avez pas le droit d'accéder à cette page"

  Scénario: Un entrepreneur individuel non diffusible, sans site déclaré (CA9, CA11)
    Sachant que l’entrepreneur individuel non diffusible "RECETTE-AVECADRESSE BASILE" a soumis une demande au registre wallet sans site déclaré
    Quand je consulte la demande au registre de "RECETTE-AVECADRESSE BASILE"
    Alors le point "Nom officiel" porte le badge de source "Sirene, diffusion partielle"
    Et le point "Adresse d’établissement" porte le badge de source "Sirene, diffusion partielle"
    Et tous les points sont « À vérifier »
    Et le point "Nom officiel" affiche "L’Annuaire masque le nom d’un entrepreneur individuel non diffusible."
    Et le point "Adresse d’établissement" affiche "L’Annuaire ne montre pas cette adresse : elle vient de l’accès de l’INSEE aux unités à diffusion partielle."
    Et le point "Site internet" affiche "Aucun site déclaré : rien à vérifier, classez ce point conforme."

  @javascript
  Scénario: Le choix « Conforme » s’enregistre au clic, sans recharger la page (RG1)
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Et que j’ouvre l’onglet « Vérification »
    Et que je classe le point "Code pays" « Conforme »
    Alors le point "Code pays" est « Conforme »
    Et le focus est sur le choix « Conforme » du point "Code pays"
    Et l’onglet sélectionné est "Vérification"
    Et le bilan des contrôles indique "1 conforme, 0 non conforme, 7 à vérifier"

  @javascript
  Scénario: Le motif d’un point non conforme s’enregistre seul, en quittant le champ (RG2)
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Et que j’ouvre l’onglet « Vérification »
    Et que je classe le point "Site internet" « Non conforme » avec le motif "Site injoignable"
    Alors le point "Site internet" est « Non conforme »
    Et le point "Site internet" affiche "Contrôle enregistré à"
    Et le bouton « Enregistrer le contrôle » n’est pas affiché

  @javascript
  Scénario: Un contrôle enregistré sans recharger la page apparaît aussitôt dans l’historique
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Et que j’ouvre l’onglet « Vérification »
    Et que je classe le point "Code pays" « Conforme »
    Et que le point "Code pays" est « Conforme »
    Et que j’ouvre l’onglet « Historique »
    Alors le panneau affiché contient "a classé le point « Code pays » conforme"

  @javascript
  Scénario: Parcourir les choix aux flèches du clavier n’enregistre rien, Espace enregistre (RG1, RGAA 7.5)
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Et que j’ouvre l’onglet « Vérification »
    Et que je passe au choix « Conforme » du point "Code pays" avec la flèche du haut, depuis « Non conforme »
    Alors le point affiché est encore « À vérifier »
    Quand j’appuie sur Espace sur le choix « Conforme » du point "Code pays"
    Alors le point "Code pays" est « Conforme »
    Et le bilan des contrôles indique "1 conforme, 0 non conforme, 7 à vérifier"

  @javascript
  Scénario: Changer d’onglet de la page après un choix « Conforme » fait aux flèches l’enregistre
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Et que j’ouvre l’onglet « Vérification »
    Et que je passe au choix « Conforme » du point "Code pays" avec la flèche du haut, depuis « Non conforme »
    Et que j’ouvre l’onglet « Historique »
    Et que je recharge la page
    Et que j’ouvre l’onglet « Vérification »
    Alors le bilan des contrôles indique "1 conforme, 0 non conforme, 7 à vérifier"

  @javascript
  Scénario: Passer à l’étape suivante après un choix « Conforme » fait aux flèches l’enregistre
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Et que j’ouvre l’onglet « Vérification »
    Et que je passe au choix « Conforme » du point "Code pays" avec la flèche du haut, depuis « Non conforme »
    Et que je clique sur "Suivant : Organisme du secteur public"
    Alors le seul point affiché est "Organisme du secteur public"
    Et le point "Code pays" est « Conforme »

  @javascript
  Scénario: Sans motif, le champ motif est signalé et relié à son erreur (CA2, CA5)
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Et que j’ouvre l’onglet « Vérification »
    Et que je classe le point "Site internet" « Non conforme » avec le motif ""
    Alors le champ motif du point "Site internet" est en erreur "Indiquez le motif de non-conformité. Il vous servira à motiver le rejet."
    Et le point "Site internet" est « À vérifier »

  Scénario: L’onglet s’ouvre sur la vue d’ensemble, avec le menu des étapes (RG12, CA12)
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Alors le menu « Vérification » propose "Vue d’ensemble, Nom officiel, Nom du service, Identifiant (SIREN), Adresse d’établissement, Site internet, Code pays, Organisme du secteur public, Habilitation, Décision"
    Et l’étape courante du menu est "Vue d’ensemble"
    Et la légende du menu indique "Vérifié à la source, Conforme d’après vous, À vérifier, Non conforme"
    Et le bandeau indique "Il vous reste 8 points à vérifier"
    Et la vue d’ensemble montre le point "Code pays" « À vérifier »
    Et la vue d’ensemble affiche "Annexe I, point 6 · FR"
    Et la vue d’ensemble affiche "Déclaration du demandeur"
    Et aucun point n’est affiché

  Scénario: Un seul point s’affiche à la fois, celui choisi dans le menu (RG12)
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Et que je choisis l’étape "Code pays" dans le menu
    Alors le seul point affiché est "Code pays"
    Et l’étape courante du menu est "Code pays"
    Et le point "Code pays" affiche "Aucun contrôle automatique : ce point se contrôle à la main."
    Et la page ne contient pas "Il vous reste"

  Scénario: « Précédent » et « Suivant » mènent à l’étape voisine (RG12)
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Et que je clique sur "Suivant : Nom officiel"
    Alors le seul point affiché est "Nom officiel"
    Quand je clique sur "Suivant : Nom du service"
    Alors le seul point affiché est "Nom du service"
    Quand je clique sur "Précédent : Nom officiel"
    Alors le seul point affiché est "Nom officiel"
    Quand je clique sur "Précédent : Vue d’ensemble"
    Alors l’étape courante du menu est "Vue d’ensemble"

  @decisions_ouvertes
  Scénario: L’étape « Décision » reprend le résultat des contrôles
    Sachant que les décisions du vérificateur du registre wallet sont ouvertes
    Et que tous les points d’identité de la demande au registre de "LOCAVÉLO" sont conformes sauf "Code pays"
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Et que je choisis l’étape "Décision" dans le menu
    Alors l’étape « Décision » affiche "Résultat des contrôles"
    Et l’étape « Décision » affiche "Déclaration du demandeur"
    Et l’étape « Décision » propose « Inscrire l’organisation », désactivé

  @decisions_ouvertes
  Scénario: Un point non conforme est signalé dans la vue d’ensemble, avec le renvoi vers la décision
    Sachant que les décisions du vérificateur du registre wallet sont ouvertes
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Et que je classe le point "Site internet" « Non conforme » avec le motif "Site injoignable"
    Et que je choisis l’étape "Vue d’ensemble" dans le menu
    Alors le bandeau indique "1 point non conforme : Site internet. Encore 7 à vérifier"
    Et le bandeau indique "Passez à la décision pour rejeter la demande."

  Scénario: Le bandeau et la vue d’ensemble suivent les contrôles enregistrés
    Sachant que tous les points d’identité de la demande au registre de "LOCAVÉLO" sont conformes sauf "Code pays"
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Alors le bandeau indique "Il vous reste 1 point à vérifier : Code pays"
    Et la vue d’ensemble montre le point "Site internet" « Conforme »

  @javascript @decisions_ouvertes
  Scénario: Classer le dernier point annonce que la décision est possible
    Sachant que les décisions du vérificateur du registre wallet sont ouvertes
    Sachant que tous les points d’identité de la demande au registre de "LOCAVÉLO" sont conformes sauf "Code pays"
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Et que j’ouvre l’onglet « Vérification »
    Et que je classe le point "Code pays" « Conforme »
    Et que le point "Code pays" est « Conforme »
    Et que je choisis l’étape "Vue d’ensemble" dans le menu
    Alors la vue d’ensemble montre le point "Code pays" « Conforme »
    Et le bandeau indique "Tous les points sont conformes. Passez à la décision pour inscrire l’organisation."
