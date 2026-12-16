## Comment tester (sandbox)

Comptes à utiliser : un compte administrateur, une personne qui a un compte sans aucun rôle, et un manager API Entreprise. Les comptes précis seront indiqués ici une fois les données prêtes sur le bac à sable.

1. **Donner le rôle** : en administrateur, ouvrir « Gestion des droits » dans l’espace admin, ajouter à la personne sans rôle la portée « Registre des parties utilisatrices du wallet » et le rôle « Vérificateur ». On voit un message de succès et le badge « Vérificateur ».
2. **Se connecter avec cette personne** : le menu montre « Vérification », sans « Espace instruction ». La page s’appelle « Demandes d’enregistrement ».
3. **Mauvaise portée** : en administrateur, choisir « API Entreprise » avec « Vérificateur ». Un message d’erreur s’affiche et rien n’est enregistré.
4. **Adresse sans compte** : un message indique qu’aucun utilisateur ne correspond.
5. **Manager** : dans « Gestion des droits », le rôle « Vérificateur » ne figure pas dans les choix. L’adresse `/verification/registre-wallet` est refusée.
6. **Retirer le rôle** : en administrateur, supprimer le droit. La personne n’a plus le lien « Vérification » et l’adresse est refusée.

## À décider ou à savoir

- La page est vide pour l’instant : la liste arrive avec DPP-243, l’onglet « Enregistrements » avec DPP-317. Est-ce d’accord pour le CA1 ?
- L’historique des décisions (CA2) viendra avec DPP-271 et les US de décision.
- En cas de refus, on revient au tableau de bord avec un message : la page du prototype (CA5) n’est pas encore faite.
- Les attributions et retraits sont enregistrés avec leur auteur et leur date, mais aucun écran ne les affiche (CA6). Est-ce suffisant ?
- RG2, RG3, RG4 et CA4 sont à mettre à jour sur le ticket, selon le commentaire en réponse.
- La règle « seul un vérificateur décide » ne se voit pas encore à l’écran : elle servira quand les demandes pourront être soumises.
