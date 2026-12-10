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
moins l’un des deux pour être enregistré. `Rulebook#formats` rend un
`WalletRegistry::RulebookFormat` (objet sans table) par colonne remplie. `sd_jwt_format` et
`mdoc_format` passent par `RulebookFormat.for`, qui rend `WalletRegistry::RulebookFormat::Missing`
quand la colonne est vide : un format absent qui ne donne ni chemin ni `Credential`, sans `nil` à
tester (cas d’un rulebook en cours de saisie).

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

## Ce qu’une utilisation enregistre

Le brouillon range des lignes qui pointent le registre : l’attestation demandée (un rulebook) et les
données demandées (des `RulebookClaim`). La structure `Credential` de la TS5 v1.6.1 (§2.4.5,
§2.4.13) n’est pas rangée : elle est **produite** à la demande par
`WalletRegistry::RulebookFormat#credential_for`, seul endroit qui la connaît, une par format.

```json
{ "format": "dc+sd-jwt", "meta": { "vct_values": ["urn:eudi:pid:1"] }, "claims": [{ "path": ["family_name"] }] }
{ "format": "mso_mdoc", "meta": { "doctype_value": "eu.europa.ec.eudi.pid.1" }, "claims": [{ "path": ["eu.europa.ec.eudi.pid.1", "family_name"] }] }
```

La copie figée de ce qui est déclaré, à l’inscription, relève du modèle de l’enregistrement (DPP-201).

## Sources et chargement

Une source produit, pour chaque rulebook, un hachage normalisé que `WalletRegistry::ImportRulebook`
charge en base. L’import est idempotent : il crée ou met à jour le rulebook, ses formats, ses
données et leurs chemins, et le retire du service s’il est marqué `retired`. Il ne déduit rien de
l’ordre des imports : chaque version porte elle-même son état.

Une seule source existe en V1 : le **relevé manuel** du catalogue de la Commission,
`db/wallet_registry/releve_catalogue_ue.yml`, lu par `WalletRegistry::RulebookSources::ManualReading`.
L’API du catalogue prévue par la TS11 (§5.3, `GET /schemas`) n’a pas d’adresse publique au
17/11/2026 : le contenu est repris à la main du dépôt
[`eudi-doc-attestation-rulebooks-catalog`](https://github.com/eu-digital-identity-wallet/eudi-doc-attestation-rulebooks-catalog).
Le bloc `source_details` garde le commit relu et la date du relevé.

```sh
bin/rails wallet_registry:load_manual_reading
```

Au premier déploiement, la migration `LoadWalletRegistryManualReading` charge le relevé : le
catalogue n’est jamais vide après un `db:migrate`, sur aucun environnement. La tâche, idempotente,
recharge le relevé à la demande. Les seeds vident ces tables comme les autres puis rechargent le
relevé : sur sandbox, un référentiel corrigé à la main repart du relevé au déploiement suivant. En
test, les specs qui lisent le référentiel chargent le relevé elles-mêmes ; Cucumber le charge une
fois avant la suite et ses troncatures épargnent les tables du registre
(`WalletRegistry::REFERENCE_TABLES`).

Les rulebooks sont **provisoires** (`provisional: true`). Le rulebook du permis de conduire renvoie à
l’ISO/IEC 18013-5 sans lister ses données : la liste vient du prototype V1 et reste à confirmer
(`provisional_note`).

### Brancher une source

Écrire une classe sous `WalletRegistry::RulebookSources` qui rend la même liste de hachages que
`ManualReading#rulebooks` (`source`, `identifier`, `version`, attributs du rulebook dont
`format_sd_jwt_vct` et `format_mdoc_doctype`, `claims` avec leurs `sd_jwt_path` et `mdoc_path`), puis appeler `WalletRegistry::ImportRulebook.call` sur
chacun. Rien d’autre ne change : le catalogue, le formulaire, l’aperçu et le récapitulatif lisent
la base.

## Ajouter une attestation au relevé manuel

1. Relire son rulebook dans le dépôt de la Commission et noter le commit.
2. Ajouter une entrée à la liste `rulebooks` :
   - `identifier` (clé courte : `pid`, `mdl`), `version` (celle du rulebook), `version_label`, `name` (en français), `category`,
     `documentation_url`, `schema_uri` (URI permanente du catalogue, TS11 §5.2.3, ou `~` tant
     qu’il n’en fournit pas), `keywords` (mots de la recherche du catalogue) ;
   - `formats` : pour chaque format, `vct_value` (SD-JWT VC, `dc+sd-jwt`) ou `doctype_value`
     (mdoc, `mso_mdoc`), une seule valeur chacun. La requête DCQL accepte une liste de vct,
     mais un rulebook n’en définit qu’un : il faudra une migration le jour où l’on en voudra
     plusieurs. Un autre format est refusé à l’import ;
   - `groups`, puis pour chaque donnée : `id` (identifiant du rulebook), `label` et `description`
     en français, `presence` (`mandatory`, `optional_by_country` ou `optional_by_issuer`) et
     `paths`, le chemin de claim **par format**.
3. Mettre à jour le bloc `source_details` (commit, date du relevé).
4. Lancer `bundle exec rspec spec/models/wallet_registry spec/services/wallet_registry`.
5. Ajouter une migration qui appelle `WalletRegistry::RulebookSources::ManualReading.import!`,
   sur le modèle de `LoadWalletRegistryManualReading`, pour que chaque environnement charge le
   nouveau relevé à son déploiement.

### Le relevé décrit toutes les versions

Le relevé est la vérité complète : chaque version d’un rulebook y a sa propre entrée, et une version
remplacée y reste. L’import refuse un relevé où une même version apparaît deux fois, ou dans lequel
deux versions d’un rulebook sont en service.

- **Nouvelle version publiée par la Commission** : ajouter une entrée avec la nouvelle `version`, et
  marquer l’ancienne `retired: true`. L’ancienne reste en base, retirée du catalogue ; les demandes
  qui la référencent la gardent.
- **Correction de notre côté** (libellé, description, mots-clés, chemin d’une donnée) : modifier
  l’entrée existante, sans changer sa `version`. L’import met à jour la même ligne, les demandes
  déjà faites pointent toujours dessus.
- **Remettre en service une version** : retirer son `retired: true`.

L’import ne supprime rien : une donnée retirée d’une entrée reste en base, proposée au catalogue.
Le cas ne s’est pas présenté ; il se traitera quand il arrivera, en tenant compte des demandes qui
l’auraient sélectionnée.

Ce relevé manuel est une solution de repli, en attendant une adresse publique pour l’API du
catalogue.
