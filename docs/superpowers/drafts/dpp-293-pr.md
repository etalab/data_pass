> PR empilée sur #1883 (DPP-206), elle-même posée sur #1875. À rebaser sur `develop` une fois les deux fusionnées.

## Contexte

La vérification des demandes au registre wallet doit être réservée à des personnes désignées. Cette PR ajoute le rôle `dinum:registre_wallet:verifier`, que seul un administrateur attribue depuis « Gestion des droits », et une page protégée `/verification/registre-wallet`. Ticket : DPP-293.

## Choix techniques

Règles retenues dans le [commentaire du ticket](https://linear.app/pole-api/issue/DPP-293/us-attribuer-le-role-de-verificateur-du-registre-wallet#comment-6b7754e1) :

- Sur le registre, valider, rejeter et demander une correction exigent le rôle de vérificateur (`Instruction::AuthorizationRequestPolicy`, utilisée aussi par la validation par API). Un instructeur ou un manager ne le peut pas sans ce rôle.
- Le rôle se contrôle sur la chaîne exacte : un admin doit aussi l’avoir, et un manager n’est pas vérificateur. Seul un admin le donne ou le retire.
- Aucune exception pour les rôles `dinum:*` : ils couvrent le registre comme les autres services. Leurs titulaires peuvent consulter ses demandes, et recevoir les courriels d’instruction avec les règles actuelles. Les autres actions d’instruction ne sont pas restreintes.
- Un vérificateur sans rôle d’instruction n’entre pas dans l’espace instruction : ses actions de décision viendront dans l’espace de vérification avec leurs US.
- La suppression des rôles `*` est un chantier à part.
- #1759 touche les mêmes écrans : la seconde PR fusionnée devra garder le rôle de vérificateur réservé aux admins.

Écarts avec le ticket, qui reste à mettre à jour (RG2, RG3, RG4, CA4) :
- CA1 : la liste arrive avec DPP-243, l’onglet « Enregistrements » avec DPP-317.
- CA2 : le retrait coupe l’accès ; l’historique des décisions dépend de DPP-271 et des US de décision.
- CA4 : ne tient plus, un manager `dinum:*` voit le registre dans « Gestion des droits ».
- CA5 : le refus renvoie au tableau de bord, sans la page du prototype.
- CA6 : les actions sont enregistrées, aucun écran ne les affiche.

## Comment tester

1. `bin/rails db:seed`.
2. `/local-sign-in?email=admin-instructeur@yopmail.com`, puis `/admin/gestion-des-droits`. Ajouter à `interne-sans-droit@yopmail.com` la portée « API Entreprise » avec « Vérificateur » : une erreur s’affiche. Avec la portée « Registre des parties utilisatrices du wallet » : le rôle est enregistré.
3. Toujours en admin, `/verification/registre-wallet` : accès refusé.
4. `/local-sign-in?email=verificateur-wallet@yopmail.com` : le lien « Vérification » ouvre la page « Demandes d’enregistrement », et il n’y a pas de lien « Espace instruction ».
5. `/local-sign-in?email=manager-apie@yopmail.com`, « Gestion des droits » : ni le registre ni « Vérificateur » ne sont proposés.
6. La restriction des décisions n’a pas encore de parcours à l’écran (soumission fermée) : elle se vérifie avec `bundle exec rspec spec/policies/instruction/authorization_request_policy_spec.rb`.

## Accessibilité (CA7)

Vérifiés dans le navigateur : l’attribution du rôle au clavier et le contraste du badge « Vérificateur » (4,95:1). Restent à tester : le zoom à 200 %, le lecteur d’écran et le focus des autres contrôles. Le formulaire des droits, déjà en place, ne relie pas ses messages d’erreur aux champs.

## Captures

Un administrateur attribue le rôle de vérificateur :

![Formulaire des droits avec le registre wallet et le rôle Vérificateur](https://github.com/user-attachments/assets/f7cf00dd-0f45-4784-bd93-bb2e5231c971)

Le rôle apparaît dans la liste :

![Liste des droits avec le badge Vérificateur](https://github.com/user-attachments/assets/6bfb4a61-a6e6-4ed1-8f87-c84a01696520)

La page du vérificateur et son lien dans l’en-tête :

![Page Demandes d’enregistrement vue par un vérificateur](https://github.com/user-attachments/assets/e4a1eac7-1581-4eec-903d-8c5c34ec8df2)

Un administrateur sans le rôle n’y a pas accès :

![Accès refusé à un administrateur sans le rôle de vérificateur](https://github.com/user-attachments/assets/9107997b-c6ed-47f2-91e6-98c9806d3ff6)

## Avant de sortir du brouillon

- [ ] J’ai relu mon diff sur GitHub
- [ ] J’ai testé dans le navigateur
- [ ] J’ai lancé l’audit d’accessibilité (si le front est touché)

## Avant de passer en Review PO/UX

- [ ] La branche est déployée sur sandbox
- [ ] Le « Comment tester » pour la PO est sur le ticket Linear
- [ ] Les données de test sont prêtes sur sandbox, et le commentaire Linear dit à quoi correspond chacune



