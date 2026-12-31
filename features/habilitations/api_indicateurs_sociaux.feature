# language: fr

Fonctionnalité: Soumission d'une demande d'habilitation API Indicateurs Sociaux Entreprises
  Contexte:
    Sachant que je suis un demandeur
    Et que je me connecte

  Scénario: Je découvre le cas d’usage avant de démarrer ma demande
    Quand je veux remplir une demande pour "API Indicateurs Sociaux Entreprises" via le formulaire "API Indicateurs Sociaux Entreprises"
    Alors la page contient "pyramide des âges, turnover et rémunération"
    Et la page contient "il crée votre compte sur le tableau de bord de l’API, où vous générez vos clés d’accès"
    Et la page contient "L’accès est accordé pour 24 mois."
    Et la page ne contient pas "Ceci est une introduction à remplir"

  Scénario: Je décris mon projet
    Quand je démarre une nouvelle demande d'habilitation "API Indicateurs Sociaux Entreprises"
    Alors la page contient "Description du projet (à quoi va-t-il servir (finalité) ? qui l’utilisera ?)"
    Et la page contient "Précisez si vous travaillez à l’échelle de l’entreprise (SIREN) ou de l’établissement (SIRET)."
    Et la page ne contient pas "Maquette du projet"
    Et la page contient "Volumétrie approximative"

  Scénario: Je vois les personnes à renseigner pour ma demande
    Quand je démarre une nouvelle demande d'habilitation "API Indicateurs Sociaux Entreprises"
    Et je renseigne les infos de bases du projet
    Et je clique sur "Suivant"
    Et je renseigne le cadre légal
    Et je clique sur "Suivant"
    Et je coche "Turnover avec filtre de confidentialité"
    Et je clique sur "Suivant"
    Et je renseigne les infos concernant les données personnelles
    Et je clique sur "Suivant"
    Alors le bloc de contact "Responsable de traitement" est affiché
    Et le bloc de contact "Délégué à la protection des données" est affiché
    Et le bloc de contact "Contact métier" est affiché
    Et la page contient "c’est elle qui utilisera les indicateurs au quotidien"
    Et aucun bloc de contact "Contact technique" n'est affiché

  Scénario: Je trouve de l’aide pour indiquer mon cadre juridique
    Quand je démarre une nouvelle demande d'habilitation "API Indicateurs Sociaux Entreprises"
    Et je renseigne les infos de bases du projet
    Et je clique sur "Suivant"
    Et j'ouvre l'accordéon "Quel texte indiquer ?"
    Alors la page contient "le cadre juridique de France Travail, qui lui permet d’accéder aux données des entreprises en lien avec l’emploi."
    Et la page contient "L’opérateur France Travail est une institution nationale publique"
    Et il y a un lien vers "https://www.legifrance.gouv.fr/codes/article_lc/LEGIARTI000038901952/"
    Et le lien "Lire l’article sur Légifrance" s’ouvre dans une nouvelle fenêtre annoncée
    Et la page contient "L’accès est accordé pour 24 mois. Au-delà, il faudra faire une nouvelle demande."

  Scénario: Je choisis mes indicateurs, avec ou sans filtre de confidentialité
    Quand je démarre une nouvelle demande d'habilitation "API Indicateurs Sociaux Entreprises"
    Et je renseigne les infos de bases du projet
    Et je clique sur "Suivant"
    Et je renseigne le cadre légal
    Et je clique sur "Suivant"
    Alors la page contient "Pyramide des âges avec filtre de confidentialité"
    Et la page contient "Pyramide des âges sans filtre de confidentialité"
    Et la page contient "Turnover avec filtre de confidentialité"
    Et la page contient "Turnover sans filtre de confidentialité"
    Et la page contient "Rémunération avec filtre de confidentialité"
    Et la page contient "Rémunération sans filtre de confidentialité"
    Et les données proposées sont dans les états suivants :
      | pyramide_ages_filtre      | cochée   |
      | pyramide_ages_sans_filtre | décochée |
      | turnover_filtre           | cochée   |
      | turnover_sans_filtre      | décochée |
      | remuneration_filtre       | cochée   |
      | remuneration_sans_filtre  | décochée |
    Et la page ne contient pas "Taux de sortie"
    Et la page ne contient pas "Stock Répartition contrats"
    Et la page contient "Le détail de chaque indicateur figure dans la documentation de l’API sur data.gouv.fr"
    Et il y a un lien vers "https://www.data.gouv.fr/"
    Quand j'ouvre l'accordéon "Avec ou sans filtre de confidentialité ?"
    Alors la page contient "les valeurs qui permettraient de reconnaître des salariés (effectif d’un croisement < 5 personnes) sont masquées. C’est le choix par défaut."
    Et la page contient "toutes les données sont transmises. Votre cadre juridique doit le permettre explicitement, et vous devez expliquer pourquoi vous en avez besoin."
    Et la page contient "Les indicateurs sont disponibles en appel unitaire ou en téléchargement de fichier : vous choisirez sur le tableau de bord de l’API."

  Scénario: Je justifie mon besoin d’indicateurs sans filtre de confidentialité
    Quand je démarre une nouvelle demande d'habilitation "API Indicateurs Sociaux Entreprises"
    Et je renseigne les infos de bases du projet
    Et je clique sur "Suivant"
    Et je renseigne le cadre légal
    Et je clique sur "Suivant"
    Alors la page contient "Pourquoi avez-vous besoin d’indicateurs sans filtre de confidentialité ?"
    Et la page contient "Expliquez en quoi les valeurs masquées vous manquent pour votre mission."
    Quand je coche "Turnover sans filtre de confidentialité"
    Et je clique sur "Suivant"
    Alors il y a un message d'erreur contenant "Pourquoi avez-vous besoin d’indicateurs sans filtre de confidentialité ? doit être rempli(e)"
    Quand je remplis "Pourquoi avez-vous besoin d’indicateurs sans filtre de confidentialité ?" avec "Les établissements de moins de 5 salariés sont au cœur de notre mission."
    Et je clique sur "Suivant"
    Et je renseigne les infos concernant les données personnelles
    Et je clique sur "Suivant"
    Et je renseigne les informations des contacts RGPD
    Et je renseigne les informations du contact métier
    Et je clique sur "Suivant"
    Alors la page contient "Les établissements de moins de 5 salariés sont au cœur de notre mission."

  Scénario: Je lis un formulaire qui parle de « données » et non de « données personnelles »
    Quand je démarre une nouvelle demande d'habilitation "API Indicateurs Sociaux Entreprises"
    Et je renseigne les infos de bases du projet
    Et je clique sur "Suivant"
    Alors la page contient "Nous avons besoin de connaître le cadre juridique qui autorise votre organisation à accéder à ces données."
    Et la page ne contient pas "données personnelles"
    Quand je renseigne le cadre légal
    Et je clique sur "Suivant"
    Et je coche "Turnover avec filtre de confidentialité"
    Et je clique sur "Suivant"
    Alors la page contient "Comment seront traitées ces données ?"
    Et la page contient "Les données ne peuvent être conservées indéfiniment"
    Et la page contient "Le traitement des données"
    Et la page ne contient pas "données personnelles"

  Scénario: Je vérifie le récapitulatif et confirme mes engagements
    Quand je démarre une nouvelle demande d'habilitation "API Indicateurs Sociaux Entreprises"
    Et je renseigne les infos de bases du projet
    Et je clique sur "Suivant"
    Et je renseigne le cadre légal
    Et je clique sur "Suivant"
    Et je clique sur "Suivant"
    Et je renseigne les infos concernant les données personnelles
    Et je clique sur "Suivant"
    Et je renseigne les informations des contacts RGPD
    Et je renseigne les informations du contact métier
    Et je clique sur "Suivant"
    Alors la page contient "Durée de l’accès"
    Et la page contient "24 mois"
    Et la page contient "et des contraintes techniques et opérationnelles liées. Je les valide."
    Et il y a un lien vers "https://data-dsn.beta.gouv.fr/documents/9/CGU_API_ISE.pdf"
    Et la page contient "Je confirme avoir le pouvoir (direct ou par délégation) d’engager la responsabilité de mon organisation."
    Et la page ne contient pas "est informé de ma demande"
    Quand j'adhère aux conditions générales
    Et je clique sur "Soumettre la demande d'habilitation"
    Alors il y a un message d'erreur contenant "Vous devez acceptez les conditions générales avant de continuer"

  Scénario: Je soumets une demande d'habilitation valide
    * je démarre une nouvelle demande d'habilitation "API Indicateurs Sociaux Entreprises"
    * je renseigne les infos de bases du projet
    * je clique sur "Suivant"

    * je renseigne le cadre légal
    * je clique sur "Suivant"

    * je coche "Turnover avec filtre de confidentialité"
    * je clique sur "Suivant"


    * je renseigne les infos concernant les données personnelles
    * je clique sur "Suivant"
    * je renseigne les informations des contacts RGPD
    * je renseigne les informations du contact métier
    * je clique sur "Suivant"

    * j'adhère aux conditions générales
    * je coche "Je confirme avoir le pouvoir (direct ou par délégation) d’engager la responsabilité de mon organisation."
    * je clique sur "Soumettre la demande d'habilitation"

    Alors il y a un message de succès contenant "soumise avec succès"
    Et je suis sur la page "Demandes et habilitations"
