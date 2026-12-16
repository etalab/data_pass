## Comment tester (DPP-243)

Sur la sandbox, après préparation des données. Les numéros de demande seront ajoutés ici quand le script aura tourné.

| Cas | Demande |
| -- | -- |
| Dans les délais (4 jours ouvrés restants) | à compléter |
| Avertissement (1 jour ouvré restant) | à compléter |
| Dernier jour | à compléter |
| Délai dépassé | à compléter |

Les délais avancent chaque jour ouvré : ces cas correspondent au jour de la préparation des données.

1. Avant la préparation des données, connectez-vous avec verificateur-wallet@yopmail.com et ouvrez « Vérification » : le message « Aucune demande n’attend de vérification. » s’affiche, s’il n’y a aucune demande soumise (CA3).
2. Après la préparation, la liste montre les demandes, la plus urgente en haut, avec leur délai (CA1, CA2).
3. Ce compte ne voit que l’onglet « Demandes d’enregistrement ».
4. Connectez-vous avec instructeur-apie@yopmail.com : le premier onglet s’appelle « Demandes d’habilitation », et aucune demande d’enregistrement n’y figure (CA7). L’adresse /verification/registre-wallet lui est refusée (CA4).

**Pas encore testable à l’écran :** le courriel au bureau d’enregistrement (CA5), car la soumission arrive avec DPP-211. Il est couvert par des tests automatiques. Le nom du service arrive aussi avec DPP-211 : d’ici là, la colonne « Service » affiche un libellé générique.

**À valider :**
- le libellé « Dernier jour », absent de la maquette ;
- le courriel part à datapass@api.gouv.fr tant que la boîte commune n’existe pas ;
- les demandes au registre n’apparaissent plus dans la liste d’instruction des rôles DINUM (ils gardent l’accès par lien direct) ;
- le bouton « Consulter » de la maquette arrivera avec DPP-296.
