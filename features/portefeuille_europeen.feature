# language: fr

Fonctionnalité: Page publique Portefeuille européen
  En tant qu’organisation qui demandera des données au portefeuille européen,
  je comprends si je dois m’enregistrer au registre, comment, et ce qu’il publiera.

  Scénario: Avant l’ouverture, un visiteur voit la page et la date d’ouverture du registre
    Quand je me rends sur le chemin "/portefeuille-europeen"
    Alors le titre de la page est "Portefeuille européen - DataPass"
    Et il y a un titre contenant "Le portefeuille européen et son registre"
    Et le fil d’Ariane mène de « Accueil » à « Portefeuille européen »
    Et l’entrée du menu « Portefeuille européen » est la page courante
    Et les sections de la page se suivent dans cet ordre :
      | Le portefeuille européen et son registre      |
      | Les acteurs du portefeuille européen          |
      | Ce qui vous concerne                          |
      | Calendrier                                    |
      | Questions fréquentes                          |
      | Suivre l’actualité de DataPass                |
    Et la page contient "Le registre ouvre le 24 décembre 2026."
    Et 2 liens « Être prévenu de l’ouverture » mènent au bloc de la lettre d’information
    Et 2 liens « Être prévenu » mènent au bloc de la lettre d’information
    Et la page ne contient pas "Enregistrer mon organisation"
    Et la page ne contient pas "Le registre des parties utilisatrices du portefeuille européen ouvre le 24 décembre 2026."

  @registre_ouvert
  Scénario: À l’ouverture, le bouton « Enregistrer mon organisation » apparaît
    Sachant que le registre du portefeuille européen est ouvert
    Quand je me rends sur le chemin "/portefeuille-europeen"
    Alors 2 liens « Enregistrer mon organisation » mènent à "/demandes/registre-wallet/nouveau"
    Et la page ne contient pas "Le registre ouvre le 24 décembre 2026."
    Et la page ne contient pas "Être prévenu de l’ouverture"
    Et la page ne contient pas de lien "Consulter le registre public"
    Et la page ne contient pas de lien "Lire la politique d’enregistrement"

  @registre_ouvert @javascript
  Scénario: Un visiteur non connecté va du bouton à l’introduction du formulaire
    Sachant que le registre du portefeuille européen est ouvert
    Et que je suis un demandeur de la commune de Clamart
    Quand je me rends sur le chemin "/portefeuille-europeen"
    Et que je clique sur le premier "Enregistrer mon organisation"
    Et que je choisis "Un agent d’une administration ou d’une collectivité"
    Et que je clique sur "Commencer l’enregistrement"
    Et que je clique sur "S’identifier avec ProConnect"
    Alors la page contient "Débuter ma demande"

  @registre_ouvert
  Scénario: Une personne connectée va directement du bouton à l’introduction du formulaire
    Sachant que le registre du portefeuille européen est ouvert
    Et que je suis un demandeur de la commune de Clamart
    Et que je me connecte
    Quand je me rends sur le chemin "/portefeuille-europeen"
    Et que je clique sur le premier "Enregistrer mon organisation"
    Alors la page contient "Débuter ma demande"

  Scénario: Le schéma présente quatre acteurs, et le registre porte les certificats
    Quand je me rends sur le chemin "/portefeuille-europeen"
    Alors la section des acteurs contient "Quatre acteurs interviennent"
    Et la section des acteurs contient "Votre organisation y récupère ensuite les certificats"
    Et la section des acteurs ne contient pas "transmet l’enregistrement"
    Et la page contient "vous le récupérez dans DataPass après votre enregistrement"

  Scénario: Les trois liens de l’accueil mènent à la page Portefeuille européen
    Quand je me rends sur la page d'accueil
    Alors l'en-tête contient un lien "Portefeuille européen" vers "/portefeuille-europeen"
    Et la tuile "Votre organisation et le portefeuille européen" mène à "/portefeuille-europeen"
    Et l’encart de l’accueil mène à "/portefeuille-europeen"

  Scénario: L’onglet Organisations est ouvert par défaut et rappelle l’habilitation
    Quand je me rends sur le chemin "/portefeuille-europeen"
    Alors l’onglet « Organisations » est sélectionné
    Et l’onglet « Organisations » contient une mise en avant "vous demandez toujours l’habilitation correspondante"

  @javascript
  Scénario: Un lien vers l’onglet Particuliers ouvre cet onglet
    Quand je me rends sur le chemin "/portefeuille-europeen#tab-particuliers-panel"
    Alors l’onglet « Particuliers » est sélectionné
    Et la page contient "Qui peut vous demander accès à vos données ?"

  Scénario: Avant l’ouverture, l’onglet Organisations dit ce que le registre publiera
    Quand je me rends sur le chemin "/portefeuille-europeen"
    Alors la page contient "À l’ouverture, vous pourrez demander les données de l’attestation d’identité de la personne. Les autres attestations, comme le permis de conduire, s’ajouteront quand elles seront disponibles."
    Et la page contient "Vous recevez un courriel qui donne le motif du rejet et les voies de recours."
    Et l’exemple de fiche publique « Exemple Vélos Libre-service » présente dans l’ordre :
      | Nom officiel | EXEMPLE VÉLOS SAS                |
      | SIREN        | 123 456 789                      |
      | Adresse      | 12 rue de l’Exemple, 69003 Lyon  |
      | Contact      | assistance@exemple-velos.example |
      | Statut       | Enregistré                       |
    Et l’exemple de fiche publique déclare « Ouvrir un compte client » puis « Livrer un vélo à domicile »

  @registre_ouvert
  Scénario: À l’ouverture, l’onglet Organisations garde les mêmes textes
    Sachant que le registre du portefeuille européen est ouvert
    Quand je me rends sur le chemin "/portefeuille-europeen"
    Alors la page contient un lien "Enregistrer mon organisation" vers "/demandes/registre-wallet/nouveau"
    Et la page contient "À l’ouverture, vous pourrez demander les données de l’attestation d’identité de la personne. Les autres attestations, comme le permis de conduire, s’ajouteront quand elles seront disponibles."
    Et la page contient "Vous recevez un courriel qui donne le motif du rejet et les voies de recours."
    Et l’exemple de fiche publique « Exemple Vélos Libre-service » présente dans l’ordre :
      | Nom officiel | EXEMPLE VÉLOS SAS                |
      | SIREN        | 123 456 789                      |
      | Adresse      | 12 rue de l’Exemple, 69003 Lyon  |
      | Contact      | assistance@exemple-velos.example |
      | Statut       | Enregistré                       |
    Et l’exemple de fiche publique déclare « Ouvrir un compte client » puis « Livrer un vélo à domicile »

  Scénario: Avant l’ouverture, la page ne renvoie ni vers le guide ni vers la politique d’enregistrement
    Quand je me rends sur le chemin "/portefeuille-europeen"
    Alors la page ne contient pas "Avant de commencer, lisez le guide pour enregistrer votre organisation"
    Et la page ne contient pas "politique d’enregistrement du registre"
    Et la page ne contient aucun lien vers "guides.data.gouv.fr"

  @registre_ouvert
  Scénario: À l’ouverture, l’onglet Organisations renvoie vers le guide et la politique d’enregistrement
    Sachant que le registre du portefeuille européen est ouvert
    Quand je me rends sur le chemin "/portefeuille-europeen"
    Alors la page contient "Avant de commencer, lisez le guide pour enregistrer votre organisation"
    Et la page contient "et la politique d’enregistrement du registre"
    Et la page contient un lien "guide pour enregistrer votre organisation" vers "https://guides.data.gouv.fr/datapass/enregistrer-votre-organisation-au-registre/parties-utilisatrices"
    Et le lien "guide pour enregistrer votre organisation" s’ouvre dans une nouvelle fenêtre annoncée
    Et le lien "guide pour enregistrer votre organisation" a pour titre "Guide pour enregistrer votre organisation - nouvelle fenêtre"
    Et la page contient un lien "politique d’enregistrement du registre" vers "https://guides.data.gouv.fr/datapass/enregistrer-votre-organisation-au-registre/politique-d-enregistrement"
    Et le lien "politique d’enregistrement du registre" s’ouvre dans une nouvelle fenêtre annoncée
    Et le lien "politique d’enregistrement du registre" a pour titre "Politique d’enregistrement du registre - nouvelle fenêtre"

  Scénario: La page ne renvoie pas vers les pages pas encore livrées
    Quand je me rends sur le chemin "/portefeuille-europeen"
    Alors la page ne contient pas de lien "Consulter le registre public"
    Et la page ne contient pas de lien "Lire la politique d’enregistrement"
