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

Le refus de détruire une demande est un `before_destroy` déclaré avec
`prepend: true` dans `AuthorizationRequest` : il passe avant toutes les
destructions en cascade, quel que soit l’ordre des associations dans le
fichier. Sans lui, la destruction des changelogs emporterait les événements de
soumission avant que le refus soit levé.

Aucun chemin de suppression de compte n’existe aujourd’hui. Celui qui sera
écrit devra traiter les utilisateurs auteurs d’événements, qui ne peuvent plus
être supprimés.

## Certification du dirigeant

Chaque session ProConnect qui certifie un dirigeant écrit une ligne
`WalletRegistry::ExecutiveCertification` : utilisateur, organisation, SIREN,
SIRET, `sub`, `acr`, `amr`, identifiant de session ProConnect (`sid`),
fournisseur d’identité (`idp_id`), heure d’authentification chez ProConnect
(`auth_time`) et heure de la certification chez DataPass (`certified_at`). Le
`sid` et l’`idp_id` permettent de retrouver la connexion dans les journaux de
ProConnect. `auth_time` et `idp_id` sont facultatifs : ProConnect ne les
garantit pas.

Il y a une seule certification par utilisateur, organisation et session
ProConnect (`sid`), garantie par l’index unique
`idx_wallet_executive_certifications_session`. Une nouvelle vérification dans
la même session ne crée rien : la première `certified_at` reste la date de la
preuve. ProConnect garantit la présence du `sid` dans l’`id_token` quand il est
demandé dans les `claims` ; s’il manque malgré tout, la vérification échoue
(`proconnect_session_missing`) plutôt que d’enregistrer une preuve
introuvable chez ProConnect.

La ligne ne dépend pas du rattachement de l’utilisateur à l’organisation : elle
survit à son départ. Tant qu’elle existe, ni l’utilisateur ni l’organisation ne
peuvent être supprimés ; un futur chemin d’effacement (suppression de compte,
demande RGPD) devra la traiter.

### État courant et historique des preuves

Deux sources, qui ne disent pas la même chose :

| Source | Sens |
| -- | -- |
| `organizations_users.dirigeant_verified_at` | l’état courant : l’utilisateur est certifié dirigeant de l’organisation aujourd’hui. Remis à vide quand ProConnect ne le certifie plus. C’est elle que lisent le scope `certified_dirigeant` et l’éligibilité. |
| `wallet_registry_executive_certifications` | l’historique des preuves : chaque certification obtenue, même si elle a pris fin depuis. |

Ne jamais lire la table pour savoir qui est certifié aujourd’hui.

### Conservation

L’événement `executive_certification` du journal d’une demande pointe vers la
certification qui l’a rendue possible. La certification porte les mêmes colonnes
de durée de vie que les événements, avec la règle `registre_wallet` :
`keep_until` sera posée à dix ans après la fin la plus tardive des
enregistrements dont le journal la cite (DPP-301 et DPP-305). Tant qu’aucun
enregistrement qui la cite n’est terminé, elle reste vide : garder.

## Durée de vie d’un événement

Deux colonnes, posées à des moments différents :

| Colonne | Écrite | Contenu |
| -- | -- | -- |
| `retention_policy` | à la création de l’événement, puis figée | la règle de conservation de la demande : `registre_wallet` pour `AuthorizationRequest::RegistreWallet`, `datapass` pour les autres demandes et pour les événements sans demande (`bulk_update`). |
| `keep_until` | à la fin de l’enregistrement | la date jusqu’à laquelle l’événement doit être gardé. Vide tant que la fin n’est pas atteinte, ce qui veut dire « garder ». |

Les règles et leurs durées sont dans `RetentionPolicy`. La règle `datapass`
n’a pas de durée : `keep_until` reste vide.

Un événement `bulk_update` n’a pas de demande : il est toujours en `datapass`,
même quand la mise à jour groupée touche des demandes du registre.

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
