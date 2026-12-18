# Paramétrage en base

`Setting` permet de changer une valeur de configuration **sans PR et sans déploiement**, depuis la page
« Réglages » de l’espace administrateur (`/admin/reglages`) ou depuis `bin/remote-console`. C’est la
seule surface de configuration manipulable quand déployer est justement ce qu’on ne peut pas faire
vite — une rotation de secret pendant un incident, par exemple.

## La chaîne de lecture

```
base de données  →  variable d’environnement  →  credentials  →  défaut déclaré
```

La première source qui répond gagne. Une valeur vide en base ne masque pas la suite de la chaîne : elle
est ignorée comme si la ligne n’existait pas.

```ruby
Setting.fetch(:insee_password)
Setting.fetch(:insee_calls_enabled)        # => true
```

## Le code déclare, la base surcharge

Une clé n’existe que si elle est déclarée dans `Setting::DEFINITIONS`. Lire ou écrire une clé inconnue
lève `Setting::UnknownKeyError` — c’est ce qui empêche la table de devenir un tiroir fourre-tout que
plus personne ne relit en PR.

```ruby
DEFINITIONS = {
  insee_password: { type: :string, env: 'INSEE_PASSWORD', credential: %i[insee_password] },
  insee_calls_enabled: { type: :enabled_unless_false, default: true },
}.freeze
```

| Clé de déclaration | Rôle |
| -- | -- |
| `type` | `:string`, `:integer`, `:duration` (stockée en secondes), `:enabled_unless_false`, `:enabled_if_true`, `:list` (séparée par virgules, points-virgules ou retours à la ligne, espaces retirés) |
| `env` | nom de la variable d’environnement consultée ensuite |
| `credential` | chemin dans les credentials, passé à `dig` |
| `default` | valeur si rien ne répond |
| `secret` | `true` : la valeur n’est jamais affichée en entier, ni dans la page ni dans le journal. À déclarer, `true` ou `false`, pour toute clé qui porte un `credential` |
| `console_only` | `true` : la clé est listée dans la page mais ne s’y modifie pas |
| `format` | `:email` : la page refuse toute saisie qui n’est pas une adresse électronique (chaque élément, pour une liste) |

`env` et `credential` sont facultatifs : un paramètre purement opérationnel n’a qu’un `default`.

⚠️ **Le `default` n’est pas passé par `cast`** : il est renvoyé tel quel. Il doit donc déjà être du type
annoncé — `6.hours` et non `21600`, `50` et non `'50'`. Seules les valeurs venant de la base, de
l’environnement ou des credentials sont converties, parce qu’elles arrivent toujours en chaîne.

`:enabled_unless_false` est délibérément plus strict que `:boolean` : la valeur est vraie **sauf si elle
vaut exactement `"false"`**. Là où `:boolean` accepte `"0"`, `"off"` ou `""` comme faux,
`:enabled_unless_false` les considère comme vrais. C’est le bon type pour un interrupteur qui coupe la
production : une faute de frappe ne doit ni couper ni rouvrir par accident.

`:enabled_if_true` est son symétrique, pour un interrupteur qui **ouvre** quelque chose : la valeur est
vraie **seulement si elle vaut exactement `"true"`**. C’est le type d’`european_wallet_registry_open`,
qui ouvre en production les pages publiques du portefeuille européen et le démarrage du registre :

```ruby
Setting.set(:european_wallet_registry_open, 'true')   # ouvrir
Setting.unset(:european_wallet_registry_open)         # refermer (défaut : false)
```

Pour la transition, l’ancienne variable `EUROPEAN_WALLET_REGISTRY_OPEN` est encore lue en repli
(`env:`), après la base : une valeur en base l’emporte toujours.

`wallet_registry_notification_email` est l’adresse du bureau d’enregistrement du registre wallet. Elle
reçoit le courriel « nouvelle demande à vérifier » à chaque soumission, à la place des vérificateurs. Son
défaut, `datapass@api.gouv.fr`, vaut tant que la boîte commune du registre n’existe pas :

```ruby
Setting.set(:wallet_registry_notification_email, 'adresse-de-la-boite@exemple.gouv.fr')
```

## Depuis la console

```ruby
Setting.fetch(:insee_password)             # lire, chaîne complète
Setting.set(:insee_password, '…')          # surcharger
Setting.unset(:insee_password)             # revenir à la chaîne (la ligne reste, sa valeur est vidée)
Setting.overridden_keys                    # ce que la base surcharge réellement
```

Une écriture est visible **immédiatement par tous les process, sur toutes les machines** : `Setting`
mémoïse ses valeurs déchiffrées, et chaque lecture vérifie d’abord la version de la table
(`COUNT(*)` et `MAX(updated_at)` sur `settings`). Une création, une modification ou une suppression
change cette version ; le cache n’est relu que dans ce cas.

La version est lue **en base, pas dans Redis**. En production, chaque machine a son Redis local
(`redis://localhost:6379/…`) : un compteur Kredis incrémenté depuis la console n’atteignait que les
process de la même machine. Un worker GoodJob sur l’autre hôte gardait ses valeurs indéfiniment —
c’est ainsi que `insee_skipped_identifiers` et `insee_calls_enabled` ont été ignorés par les jobs en
octobre 2026. `StaticApplicationRecord` repose encore sur un compteur Kredis et a la même limite.

Les valeurs et leur version sont mémoïsées **ensemble**, en une seule affectation : un thread qui lit
la table pendant qu’un autre recharge ne peut pas ranger des valeurs périmées sous une version plus
récente.

`Setting.invalidate_cache!` ne vide plus que le cache du process courant ; il n’est jamais nécessaire
après une écriture.

## Ce que ça ne remplace pas

- **Les valeurs lues au boot.** `config/initializers/sentry.rb`, `omniauth.rb` et `mailjet.rb` lisent
  avant que la base soit disponible. Elles restent en credentials. Le précédent est
  `dynamic_authorization_types.rb`, obligé de se protéger par `table_exists?` pour ne pas casser un
  `db:create`.
- **L’amorçage.** `DATABASE_URL` et les clés de chiffrement ne peuvent pas vivre dans la base.
- **`FeatureFlag`.** Ses règles sont des lambdas, pas des valeurs : `user&.admin?` ne se range pas dans
  une ligne. Seuls les drapeaux qui sont de vraies valeurs pourraient migrer ici, plus tard.

## Depuis l’espace administrateur

La page « Réglages » liste toutes les clés de `DEFINITIONS`, rangées par domaine
(`Setting::Group::KEYS_BY_NAME`), avec la valeur lue et son dernier changement. Une valeur enregistrée
en base porte le badge « Surchargé » ; la **source** (base, variable d’environnement, credentials ou
défaut) est rappelée sur la page d’un réglage. Une clé ajoutée à `DEFINITIONS` sans être rangée dans
un groupe reste listée, sous « Autres réglages ». Un administrateur modifie une clé à la fois :

- la saisie est contrôlée selon le type (`Setting::ValueParser`) : un entier ou une durée en chiffres,
  un interrupteur sur « Activé » ou « Désactivé », une liste d’un élément par ligne. `Setting.set`, en
  console, ne fait pas ce contrôle ;
- la **raison du changement est obligatoire** ;
- « Retirer la surcharge », sur la page d’un réglage surchargé, vide la valeur en base : la clé reprend la suite de la chaîne.

Chaque changement crée un `AdminEvent` (`setting_updated` ou `setting_reset`) avec l’auteur, la date,
la raison, et la valeur affichée et la source avant et après. `AdminEvent#reason` n’est exigée que pour
ces deux événements ; les autres actions d’administration gardent leur raison sur leur propre entité.
C’est pour que cet événement garde son entité que retirer une surcharge ne détruit plus la ligne.

**Un changement fait en console n’est pas consigné** : il n’a pas d’auteur.

## Sécurité

La colonne `value` est chiffrée (`encrypts :value, deterministic: false`), comme `Webhook#secret`. Deux
conséquences voulues :

- un dump de production restauré ailleurs ne livre pas les valeurs ;
- Rails ajoute automatiquement les attributs chiffrés à `filter_parameters`, donc `value` n’apparaît ni
  dans `inspect` ni dans les logs. `Setting.fetch` et `record.value` renvoient bien la valeur réelle.

Trois garde-fous viennent avec la page d’administration :

- **le secret est déclaré, pas déduit** (`secret: true`). La page et le journal n’en montrent que le
  début : quatre caractères au plus, et jamais plus du tiers de la valeur (deux caractères d’un secret
  de huit, aucun d’un secret de deux). Le champ de saisie d’un secret est toujours vide, y compris
  quand la page revient avec une erreur, et une case « Afficher » permet de relire sa saisie ;
- **`console_only: true`** garde hors de la page un réglage que tout administrateur ne doit pas pouvoir
  basculer. C’est le cas de `proconnect_id_token_signature_check` ;
- rien ne s’écrit pendant une impersonation, et l’auteur consigné est toujours l’administrateur réel.

## Ordre de déploiement

`Setting` fonctionne avant que sa migration ait tourné : si la table n’existe pas, la chaîne reprend à
la variable d’environnement. Le code peut donc partir avant la migration sans rien casser, et se répare
tout seul dès qu’elle est passée.

**Seule l’absence de table est rattrapée.** Toute autre erreur SQL — timeout, transaction avortée,
connexion coupée — **remonte**. C’est volontaire : `insee_calls_enabled` a `true` pour défaut, donc
avaler un hoquet de base rouvrirait silencieusement les appels INSEE au pire moment. Une lecture qui
échoue doit échouer bruyamment, pas rendre la main au défaut.

Pour la même raison, une ligne que l’environnement ne sait pas déchiffrer — un dump de production
restauré ailleurs, exactement le scénario que le chiffrement protège — est **ignorée individuellement**
et signalée à Sentry, au lieu de faire tomber toutes les clés avec elle.
