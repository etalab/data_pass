# Journal des événements et conservation

Le journal d’une demande est la table `authorization_request_events`. Chaque
action sur une demande y écrit un événement (`AuthorizationRequestEvent`) :
sa date (`created_at`), son auteur (`user_id`, ou aucun pour un événement
`system_*`), son nom (`name`) et l’entité qui en porte le détail (`entity`).
Pour une soumission ou une modification par API, l’entité est un
`AuthorizationRequestChangelog`, dont le champ `diff` garde les valeurs avant
et après.

Ajouter un événement : [Ajout d’un nouvel événement](./ajout_evenement.md).

## Pourquoi le journal doit durer

Pour le registre wallet, le bureau d’enregistrement conserve les informations
de l’enregistrement et toutes leurs modifications pendant **dix ans après la
fin de l’enregistrement** (règlement d’exécution 2025/848, art. 10).

## Ce qui empêche le journal de disparaître

| Geste | Effet |
| -- | -- |
| `authorization_request.destroy` | refusé (`ActiveRecord::DeleteRestrictionError`) dès que la demande a un événement. Une demande sans événement, par exemple annulée pendant sa création, se détruit normalement. |
| Supprimer un brouillon depuis l’interface | archivage (`archive`) : la demande et son journal restent en base. |
| `user.destroy` | refusé dès que l’utilisateur est l’auteur d’un événement. |
| `user.delete` ou SQL direct | refusé par la base : `authorization_request_events.user_id` est une clé étrangère vers `users`. |

L’association `events_without_bulk_update` est déclarée avant les autres dans
`AuthorizationRequest` : le refus passe avant la destruction des changelogs,
qui emporterait les événements de soumission.

## Certification du dirigeant

Chaque vérification réussie par ProConnect Dirigeant écrit une ligne
`WalletRegistry::ExecutiveCertification` : utilisateur, organisation, SIREN,
SIRET, `sub`, `acr`, `amr`, identifiant de session ProConnect (`sid`),
fournisseur d’identité (`idp_id`), heure d’authentification (`auth_time`) et
heure de la vérification. Ces identifiants permettent de retrouver la connexion
dans les journaux de ProConnect. La ligne ne dépend pas du rattachement de
l’utilisateur à l’organisation : elle survit à son départ, et l’utilisateur
comme l’organisation ne peuvent plus être supprimés tant qu’elle existe.

L’événement `executive_certification` du journal d’une demande pointe vers la
certification qui l’a rendue possible. La certification porte les mêmes colonnes
de durée de vie que les événements, avec la règle `registre_wallet`.

## Durée de vie d’un événement

Deux colonnes, posées à des moments différents :

| Colonne | Écrite | Contenu |
| -- | -- | -- |
| `retention_policy` | à la création de l’événement, puis figée | la règle de conservation de la demande : `registre_wallet` pour `AuthorizationRequest::RegistreWallet`, `datapass` pour les autres demandes et pour les événements sans demande (`bulk_update`). |
| `keep_until` | à la fin de l’enregistrement | la date jusqu’à laquelle l’événement doit être gardé. Vide tant que la fin n’est pas atteinte, ce qui veut dire « garder ». |

Les règles et leurs durées sont dans `RetentionPolicy`. La règle `datapass`
n’a pas de durée : `keep_until` reste vide.

### Poser `keep_until` à la fin d’un enregistrement

Toute transition qui met fin à un enregistrement du registre (révocation,
annulation) appelle l’interactor :

```ruby
SetAuthorizationRequestEventsKeepUntil.call(authorization_request:, ended_at: Time.zone.now)
```

Il pose `keep_until` à dix ans après `ended_at` sur les événements du registre,
sans jamais raccourcir une date déjà posée. Un événement écrit après la fin (un
message, par exemple) garde `keep_until` vide jusqu’au prochain appel.

### Effacement

Aucun effacement automatique n’existe. Un futur effacement ne doit toucher que
les événements dont `keep_until` est posée et passée :

```ruby
AuthorizationRequestEvent.where(keep_until: ...Date.current)
```

L’index `idx_auth_req_events_retention` (`retention_policy`, `keep_until`)
sert cette recherche.
