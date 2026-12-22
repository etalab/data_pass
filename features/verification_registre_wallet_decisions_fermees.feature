# language: fr

Fonctionnalité: Décisions du vérificateur fermées au registre wallet
  Tant que les décisions ne sont pas ouvertes, le vérificateur consulte les demandes et contrôle
  les points d’identité, mais ne peut ni inscrire ni rejeter.

  Contexte:
    Sachant que l’organisation "LOCAVÉLO" a soumis une demande au registre wallet le "12/10/2026"
    Et que tous les points d’identité de la demande au registre de "LOCAVÉLO" sont conformes
    Et que je suis un vérificateur du registre wallet
    Et que je me connecte

  Scénario: Le vérificateur consulte la demande sans pouvoir l’inscrire
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Alors la page contient "Les décisions du vérificateur ne sont pas encore ouvertes"
    Et la page ne contient pas "Inscrire l’organisation"
    Et la page contient "Tous les points sont conformes."

  Scénario: L’annonce des décisions fermées laisse toute la largeur au titre de la demande
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Alors l’annonce des décisions fermées est sous l’en-tête de la demande, sur toute la largeur

  Scénario: L’étape « Décision » annonce que les décisions sont fermées, sans bouton ni phrase d’inscription
    Quand je consulte la demande au registre de "LOCAVÉLO"
    Et que je choisis l’étape "Décision" dans le menu
    Alors la page contient "Les décisions du vérificateur ne sont pas encore ouvertes"
    Et la page ne contient pas "Inscrire l’organisation"
    Et la page ne contient pas "vous pouvez inscrire l’organisation"
