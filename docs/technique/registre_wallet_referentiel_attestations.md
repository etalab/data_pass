# Registre wallet : registre des rulebooks

Le registre des rulebooks dit quelles attestations et quelles données une organisation peut demander
dans une utilisation prévue du registre wallet (DPP-205). En V1, il contient le PID et le permis de
conduire mobile du catalogue de la Commission européenne, et rien d’autre (décision D-18).

## Modèle

| Table | Modèle | Contenu |
| -- | -- | -- |
| `wallet_registry_rulebooks` | `WalletRegistry::Rulebook` | Un rulebook dans une version : `source`, `identifier` (`pid`, `mdl`), `version`, nom, catégorie, lien, mots-clés, `format_sd_jwt_vct` et `format_mdoc_doctype` (identifiant du type dans chaque format proposé), `source_details` (provenance du relevé), `provisional`, `retired_at` |
| `wallet_registry_rulebook_claims` | `WalletRegistry::RulebookClaim` | Une donnée : identifiant, libellé et description en français, `requirement` (`mandatory`, `optional_by_country`, `optional_by_issuer`), groupe, ordre, et son chemin dans chaque format, `sd_jwt_path` et `mdoc_path` |

Les formats ne sont pas une table. Un rulebook propose le SD-JWT VC (`dc+sd-jwt`) quand
`format_sd_jwt_vct` est rempli, le mdoc (`mso_mdoc`) quand `format_mdoc_doctype` l’est, et au
moins l’un des deux pour être enregistré. `Rulebook#formats` rend un objet sans table par colonne
remplie, `WalletRegistry::RulebookFormat::SdJwt` ou `WalletRegistry::RulebookFormat::Mdoc` : chacun
porte son identifiant TS5, son `meta` et le chemin d’une donnée dans ce format. Ajouter un format,
c’est ajouter une sous-classe et sa colonne.

Les chemins sont rangés et non calculés : le SD-JWT VC de la PID renomme ou imbrique 17 données sur
24 (`birth_date` en mdoc, `birthdate` en SD-JWT ; `resident_street` sous `address`), et le
namespace mdoc du permis (`org.iso.18013.5.1`) n’est pas son doctype (`org.iso.18013.5.1.mDL`). Une
donnée absente d’un format a un chemin vide pour lui (`resident_house_number` n’existe qu’en
SD-JWT). Le groupe et l’ordre des données ne viennent pas des rulebooks : ils sont propres au relevé,
pour l’affichage.

`source` vaut `eu_catalog` (catalogue de la Commission), `national` (rulebook national) ou `custom`
(rulebook défini dans DataPass). Un rulebook est unique par `source`, `identifier` et `version`.

Un rulebook ne se supprime pas : il se **retire** (`retired_at`). Le catalogue de l’étape ne propose
que les rulebooks disponibles (`WalletRegistry::Rulebook.available`) ; un brouillon qui cite un
rulebook retiré reste lisible.

`WalletRegistry::Rulebook.search` cherche directement en base, sans colonne dérivée à entretenir :
le nom, les mots-clés et les libellés des données, sans tenir compte de la casse ni des accents
(extension PostgreSQL `unaccent`).

## Ce qu’une utilisation enregistre

Le brouillon range des lignes qui pointent le registre : l’attestation demandée (un rulebook) et les
données demandées (des `RulebookClaim`). La structure `Credential` de la TS5 v1.6.1 (§2.4.5,
§2.4.13) n’est pas rangée : elle est **produite** à la demande par
`WalletRegistry::RulebookFormat#credential_for`, seul endroit qui la connaît, une par format.

```json
{ "format": "dc+sd-jwt", "meta": { "vct_values": ["urn:eudi:pid:1"] }, "claims": [{ "path": ["family_name"] }] }
{ "format": "mso_mdoc", "meta": { "doctype_value": "eu.europa.ec.eudi.pid.1" }, "claims": [{ "path": ["eu.europa.ec.eudi.pid.1", "family_name"] }] }
```

`credential_for` relit le référentiel à chaque appel : une correction en place (un chemin, par
exemple) change ce que déclarent les demandes. Avant l’inscription, c’est voulu, puisqu’un chemin
corrigé est un bug corrigé. Après, l’enregistrement doit garder ce qui a été déclaré : il devra
sauvegarder ses données au format de la TS5 v1.6.1 à l’inscription (DPP-297, RG3) et ne plus relire
le référentiel. **Ce n’est pas encore fait** : tant que DPP-297 ne l’implémente pas, corriger un
chemin dans le relevé change dans l’heure ce qu’une organisation déjà inscrite déclare demander.

## Sources et chargement

Une source produit, pour chaque rulebook, un hachage normalisé que `WalletRegistry::ImportRulebook`
charge en base. L’import est idempotent : il crée ou met à jour le rulebook, le remet en service
s’il était retiré, et supprime les données qui n’y figurent plus.

Une seule source existe en V1 : le **relevé manuel** du catalogue de la Commission,
`db/wallet_registry/releve_catalogue_ue.yml`, lu par `WalletRegistry::RulebookSources::ManualReading`.
L’API du catalogue prévue par la TS11 (§5.3, `GET /schemas`) n’a pas d’adresse publique au
17/11/2026 : le contenu est repris à la main du dépôt
[`eudi-doc-attestation-rulebooks-catalog`](https://github.com/eu-digital-identity-wallet/eudi-doc-attestation-rulebooks-catalog).
Le bloc `source_details` garde le commit relu et la date du relevé.

```sh
bin/rails wallet_registry:load_manual_reading
```

Le job `LoadWalletRegistryManualReadingJob` recharge le relevé toutes les heures sur staging,
sandbox et production (`config/schedule.yml`) : un relevé mis à jour est en base au plus tard une
heure après son déploiement, sans geste de plus. Il ne dépend pas des migrations, que le déploiement
saute quand `db/migrate` n’a pas changé. Aucune migration ne charge le relevé. La tâche, idempotente,
le recharge à la demande : la lancer après un déploiement qui ne peut pas attendre le job, par
exemple quand le premier écran qui lit le référentiel part dans la même mise en production. Sur
sandbox, le déploiement recharge le schéma au lieu de migrer. Les seeds vident ces tables comme les
autres puis rechargent le relevé : sur sandbox, un référentiel corrigé à la main repart du relevé au déploiement suivant. En
test, les specs qui lisent le référentiel chargent le relevé elles-mêmes ; Cucumber le charge une
fois avant la suite et ses troncatures épargnent les tables du registre
(`WalletRegistry::REFERENCE_TABLES`).

Les rulebooks sont **provisoires** (`provisional: true`). Le rulebook du permis de conduire renvoie à
l’ISO/IEC 18013-5 sans lister ses données : la liste vient du prototype V1 et reste à confirmer
(`provisional_note`).

### Brancher une source

Écrire une classe sous `WalletRegistry::RulebookSources` qui rend la même liste de hachages que
`ManualReading#rulebooks` (`source`, `identifier`, `version`, attributs du rulebook dont
`format_sd_jwt_vct` et `format_mdoc_doctype`, `claims` avec leurs `sd_jwt_path` et `mdoc_path`),
puis appeler `WalletRegistry::ImportRulebook.call` sur chacun et retirer les autres versions de la
source, comme `ManualReading#import!`. Rien d’autre ne change : le catalogue, le formulaire, l’aperçu et le récapitulatif lisent
la base.

## Ajouter une attestation au relevé manuel

1. Relire son rulebook dans le dépôt de la Commission et noter le commit.
2. Ajouter une entrée à la liste `rulebooks`. Les clés sont les colonnes des tables : une clé
   inconnue fait échouer l’import (`ActiveModel::UnknownAttributeError`), une clé omise est vidée
   en base. La colonne « Source » dit où prendre chaque valeur.

   | Clé | Source |
   | -- | -- |
   | `identifier` | À nous : clé courte (`pid`, `mdl`) |
   | `version` | Historique des versions, en tête du rulebook |
   | `name`, `category`, `version_label`, `keywords` | À nous, en français ; `keywords` nourrit la recherche du catalogue |
   | `documentation_url` | Lien vers le fichier du rulebook dans le dépôt |
   | `schema_uri` | URI permanente du catalogue (TS11 §5.2.3), `~` tant qu’il n’en fournit pas |
   | `format_sd_jwt_vct` | Section SD-JWT VC du rulebook : le `vct`. Omise si le rulebook ne définit pas de SD-JWT VC |
   | `format_mdoc_doctype` | Section mdoc du rulebook : le `doctype`. Omise si le rulebook ne définit pas de mdoc |
   | `provisional_note` | À nous : ce qui reste à confirmer. Omise sinon |

   Un seul vct par rulebook : la requête DCQL en accepte une liste, mais un rulebook n’en définit
   qu’un ; il faudra une migration le jour où l’on en voudra plusieurs.

   Les données se rangent dans `groups` : le nom du groupe (`name`) et l’ordre du fichier sont à
   nous, pour l’affichage. Pour chaque donnée :

   | Clé | Source |
   | -- | -- |
   | `identifier` | Tableau des « Data Identifier » du rulebook (§3), première colonne |
   | `label`, `description` | À nous, en français, d’après la colonne « Definition » |
   | `requirement` | Présence de la donnée dans le rulebook : `mandatory`, `optional_by_country` ou `optional_by_issuer` |
   | `sd_jwt_path` | Tableau d’encodage SD-JWT VC, nom de la claim découpé sur les points (`address.locality` donne `[address, locality]`). Omise si la donnée n’y figure pas |
   | `mdoc_path` | `[<namespace>, <attribute identifier>]`, d’après le tableau d’encodage mdoc. Omise si la donnée n’y figure pas |
3. Mettre à jour le bloc `source_details` (commit, date du relevé).
4. Lancer `bundle exec rspec spec/models/wallet_registry spec/services/wallet_registry`.
5. Déployer : le job recharge le relevé dans l’heure. Aucune migration à ajouter.

### Le relevé liste les versions en service

Le relevé ne contient que les versions en service, une par rulebook : l’import refuse un relevé où
un rulebook apparaît deux fois. Les versions de la source absentes du relevé sont retirées du
service (`retired_at`), sans être supprimées ; une version qui revient dans le relevé est remise en
service. Le relevé déployé fait donc foi, y compris après le retour à une release précédente.

- **Nouvelle version publiée par la Commission** : remplacer la `version` de l’entrée, puis relire
  chaque tableau d’encodage. L’ancienne version reste en base, retirée du catalogue ; les demandes
  qui la référencent la gardent.
- **Correction de notre côté** : tant qu’aucune utilisation prévue ne demande la version, modifier
  l’entrée existante, sans changer sa `version` ; l’import met à jour la même ligne. Dès qu’une
  utilisation (brouillon compris) la demande, la version est figée et il faut publier une nouvelle
  version.

Une version demandée refuse tout changement de ce que l’organisation accepte ou de ce que la fiche
publie : `name`, `category`, `version_label`, les formats d’un rulebook ; `identifier`, `label`,
`requirement`, `group_name`, `description`, `position` et les chemins d’une donnée ; et l’ajout ou
la suppression d’une donnée ou de la version. Restent modifiables `keywords`, `documentation_url`,
`schema_uri`, `provisional`, `provisional_note`, `source_details` et `retired_at`. La règle est dans
les modèles : l’import, la console et les seeds la respectent de la même façon. L’import lève
`WalletRegistry::RequestedVersionFrozen`, qui nomme le rulebook, sa version et ce qui a changé, et
le relevé entier reste tel qu’il était.

Rejouer le même relevé ne change rien et passe. Un relevé qui modifie une version demandée échoue :
publier une nouvelle version, et décider ensuite quoi faire des utilisations restées sur l’ancienne
(le parcours de passage à la nouvelle version relève du ticket sur le cycle de vie).

Ce relevé manuel est une solution de repli, en attendant une adresse publique pour l’API du
catalogue.
