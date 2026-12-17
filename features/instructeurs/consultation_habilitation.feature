# language: fr

Fonctionnalité: Instruction: consultation d'une demande d'habilitation
  Un instructeur peut consulter une demande d'habilitation et y voir des informations relatives aux entités

  Contexte:
    Sachant que je suis un instructeur "API Entreprise"
    Et que je suis un instructeur "API Impôt Particulier"
    Et que je suis un instructeur "API Particulier"
    Et que je me connecte

  Scénario: Je vois les informations sur l'organisation et le demandeur
    Quand je me rends sur une demande d'habilitation "API Entreprise" de l'organisation "Ville de Clamart" en brouillon
    Alors la page contient "COMMUNE DE CLAMART"
    Et la page contient "1 PL MAURICE GUNSBOURG"
    Et la page contient "92140 CLAMART"
    Et la page contient "DUPONT Jean"
    Et la page contient "Adjoint au Maire"

  Scénario: Le cadre juridique reprend les libellés du formulaire Produits DINUM
    Sachant que je suis un instructeur "Éligibilité d'accès aux produits et services mis à disposition par la DINUM"
    Quand je me rends sur une demande d'habilitation "Éligibilité d'accès aux produits et services mis à disposition par la DINUM" validée
    Alors la page contient "Le cadre juridique de mise à disposition des produits et services opérés par la DINUM"
    Et la page contient "URL du texte justificatif"
    Et la page ne contient pas "Lien relatif au traitement"

  Scénario: Le cadre juridique Produits DINUM restitue le document justificatif
    Sachant que je suis un instructeur "Éligibilité d'accès aux produits et services mis à disposition par la DINUM"
    Quand je me rends sur une demande d'habilitation "Éligibilité d'accès aux produits et services mis à disposition par la DINUM" validée
    Et cette demande possède un document justificatif au cadre juridique
    Et que je me rends sur la dernière demande à instruire
    Alors la page contient "Document justificatif"
    Et la page contient "dummy.pdf"
    Et la page ne contient pas "Document relatif au traitement"

  Scénario: Le cadre juridique Produits DINUM restitue les précisions sur la nature de l’organisme
    Sachant que je suis un instructeur "Éligibilité d'accès aux produits et services mis à disposition par la DINUM"
    Quand je me rends sur une demande d'habilitation "Éligibilité d'accès aux produits et services mis à disposition par la DINUM" validée
    Et cette demande précise la nature de l’organisme avec "Groupement rattaché au ministère de la Culture"
    Et que je me rends sur la dernière demande à instruire
    Alors la page contient "Précisions sur la nature de l’organisme"
    Et la page contient "Groupement rattaché au ministère de la Culture"

  Scénario: Une demande Produits DINUM antérieure s’affiche sans les précisions
    Sachant que je suis un instructeur "Éligibilité d'accès aux produits et services mis à disposition par la DINUM"
    Quand je me rends sur une demande d'habilitation "Éligibilité d'accès aux produits et services mis à disposition par la DINUM" validée
    Alors la page contient "Le cadre juridique de mise à disposition des produits et services opérés par la DINUM"
    Et la page ne contient pas "Précisions sur la nature de l’organisme"

  Scénario: Les autres formulaires conservent les libellés génériques du cadre juridique
    Quand je me rends sur une demande d'habilitation "API Impôt Particulier" validée
    Alors la page contient "Lien relatif au traitement"
    Et la page ne contient pas "URL du texte justificatif"

  Scénario: Je vois l'adresse IP publique et l'adresse du contact technique sur une demande DGFiP
    Quand je me rends sur une demande d'habilitation "API Impôt Particulier" validée
    Alors la page contient "192.0.2.10"
    Et la page contient "10 rue de la Paix, 75002 Paris"

  Scénario: Je vois un bouton pour consulter l'habilitation validée d'une demande de réouverture
    Quand je me rends sur une demande d'habilitation "API Entreprise" réouverte
    Alors il y a un bouton "Consulter l'habilitation"

  Scénario: Je ne vois pas d'onglet pour consulter les habilitations d'une demande sans habilitation
    Quand je me rends sur une demande d'habilitation "API Entreprise" en brouillon
    Alors la page ne contient pas "Toutes les habilitations"

  Scénario: Je vois un onglet pour consulter les habilitations d'une demande validée
    Quand je me rends sur une demande d'habilitation "API Entreprise" validée
    Et que je clique sur "Toutes les habilitations"
    Alors la page contient "Historique des habilitations liées à cette demande"

  Scénario: Je peux naviguer d'une demande validée à une habilitation et revenir sur la demande
    Quand je me rends sur une demande d'habilitation "API Entreprise" validée
    Et que je clique sur "Toutes les habilitations"
    Et que je clique sur "Consulter l'habilitation"
    Alors la page contient "créée par la"
    Et la page contient "via le cas d’usage"
    Et la page contient "demande D"
    Et que je clique sur "demande D"
    Alors la page contient "Toutes les habilitations"

  Scénario: Je vois les habilitations de sandbox et production d'une demande DGFiP validée
    Quand je me rends sur une demande d'habilitation "API Impôt Particulier" validée
    Et que je clique sur "Toutes les habilitations"
    Alors la page contient "Bac à sable"
    Et la page contient "Production"

  Scénario: Je ne vois pas de mention de production dans le titre d'une habilitation sandbox
    Quand je me rends sur une demande d'habilitation "API Impôt Particulier" validée
    Et que je clique sur "Toutes les habilitations"
    Et que je clique sur le dernier "Consulter l'habilitation"
    Alors la page ne contient pas "Production"

  Scénario: Je ne vois pas de bouton "Démarrer ma demande d'habilitation en production" sur une habilitation sandbox
    Quand je me rends sur une demande d'habilitation "API Impôt Particulier" validée
    Et que je clique sur "Toutes les habilitations"
    Et que je clique sur le dernier "Consulter l'habilitation"
    Et la page ne contient pas "Démarrer ma demande d'habilitation en production"

  Scénario: Je vois les messages de validation pour une demande APIPFC avec habilitation auto-générée
    Quand je me rends sur la demande instruction d'une API Particulier avec champs FranceConnect intégrés validée
    Et que je clique sur "Toutes les habilitations"
    Alors la page contient "Habilitation FranceConnect automatiquement délivrée"
    Et la page contient "Habilitation API Particulier"
