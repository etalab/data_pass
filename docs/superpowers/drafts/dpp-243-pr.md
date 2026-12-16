> PR empilée sur #1887 (DPP-293). À rebaser sur `develop` une fois la pile fusionnée.

## Contexte

Le registre publie un délai de vérification de 5 jours ouvrés. Le vérificateur doit voir les demandes à vérifier, la plus urgente d’abord, et savoir avant le dépassement qu’une demande approche de la limite. Ticket : DPP-243.

## Choix techniques

- La liste remplit la page de DPP-293 et partage la barre d’onglets du tableau de bord d’instruction. La déplacer dans le contrôleur d’instruction aurait obligé à ouvrir son contrôle d’accès aux vérificateurs sans rôle d’instruction.
- Les jours fériés sont calculés (`FrenchBusinessCalendar`), sans nouvelle gem : les 11 jours nationaux, sans les jours propres à l’Alsace-Moselle.
- Le courriel C2 part à `Setting.fetch(:wallet_registry_notification_email)`. La soumission au registre n’envoie rien d’autre, pour qu’aucun vérificateur ni instructeur ne le reçoive à son adresse personnelle. Les autres courriels restent à DPP-242.
- CA7 : les demandes au registre sortent de la liste « Demandes d’habilitation ». Les rôles `dinum:*` gardent la consultation par lien direct, mais ne les trouvent plus dans cette liste (à rapprocher de DPP-293 RG4).
- « Dernier jour » (5e jour ouvré) est un libellé ajouté : la maquette n’en prévoit pas.
- Le titre de la page change (« Demandes et enregistrements »), comme sur la maquette : le scénario de DPP-293 est ajusté.
- L’onglet « Liste des habilitations » garde son nom et n’est pas filtré. Une demande au registre validée par API (permise par DPP-293) pourrait sans doute y apparaître : non testé, à voir avec CA7.
- Hors périmètre : « Consulter » (DPP-296), recherche et filtres (DPP-318), onglet « Enregistrements » (DPP-317), états de correction (DPP-298).

## Avec DPP-211

La soumission n’existe pas sur cette base. À la fusion des deux branches, des conflits sont attendus sur `registre_wallet.rb` et `registre_wallet_notifier.rb` (garder le `submit` de cette PR). Le libellé « En cours de vérification » reprend à l’identique le mécanisme de DPP-211. La colonne « Service » affiche `name` : le nom du service apparaîtra avec DPP-211.

## Comment tester

1. `bin/rails db:seed`, puis créer quatre demandes soumises (la soumission à l’écran arrive avec DPP-211) :
   ```sh
   bin/rails runner '[1, 6, 8, 12].zip(Organization.order(:id).limit(4)).each { |days, organization| AuthorizationRequest::RegistreWallet.new(form_uid: "registre-wallet", applicant: User.find_by!(email: "dem-commune@yopmail.com"), organization:, state: "submitted", last_submitted_at: days.days.ago).save!(validate: false) }'
   ```
2. `/local-sign-in?email=verificateur-wallet@yopmail.com`, lien « Vérification » : un seul onglet, quatre demandes, de la plus urgente à la moins urgente, avec les badges.
3. `/local-sign-in?email=instructeur-apie@yopmail.com` : seul le nom de l’onglet « Demandes d’habilitation » change, et `/verification/registre-wallet` est refusé.
4. Courriel C2 (testé à partir de l’envoi des notifications, pas d’une vraie soumission) : `bundle exec rspec spec/notifiers/registre_wallet_notifier_spec.rb spec/mailers/wallet_registry_mailer_spec.rb`.

## Accessibilité (CA6)

Corrigé : le défilement horizontal de toute la page à 320 et 640 px. Vérifiés dans Chrome : les onglets au clavier et le lien d’évitement. Restent à tester : lecteur d’écran, zoom à 200 %, focus de tous les éléments.

## Captures

Données de test locales.

Vue d’un vérificateur : la demande la plus urgente en haut, avec chaque état du délai.

![Liste des demandes à vérifier avec les quatre états du délai](https://github.com/user-attachments/assets/327d7270-6cb5-4589-986e-0dbb44102c35)

Vue d’un instructeur qui est aussi vérificateur : les trois onglets.

![Les trois onglets, liste des demandes d’enregistrement](https://github.com/user-attachments/assets/d3f18ec0-9fde-40ba-91f0-76566d2af998)

L’onglet renommé « Demandes d’habilitation » :

![Onglet Demandes d’habilitation du tableau de bord d’instruction](https://github.com/user-attachments/assets/8f87b75f-6150-40b9-a31c-816640d4d7c4)

Aucune demande à vérifier (CA3) :

![Message affiché quand aucune demande n’attend de vérification](https://github.com/user-attachments/assets/de265aea-6386-4032-bbaa-440f9bdc0ac5)

À 375 px de large, le tableau défile seul :

<img src="https://github.com/user-attachments/assets/11a08a5c-b272-428e-accc-b828f9f1a8df" alt="Liste sur un écran étroit" width="240">

## Avant de sortir du brouillon

- [ ] J’ai relu mon diff sur GitHub
- [ ] J’ai testé dans le navigateur
- [x] J’ai lancé l’audit d’accessibilité (si le front est touché)

## Avant de passer en Review PO/UX

- [ ] La branche est déployée sur sandbox
- [ ] Le « Comment tester » pour la PO est sur le ticket Linear
- [ ] Les données de test sont prêtes sur sandbox, et le commentaire Linear dit à quoi correspond chacune


