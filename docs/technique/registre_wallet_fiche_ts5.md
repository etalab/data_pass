# Registre wallet : données de la fiche TS5

La fiche d’enregistrement d’une partie utilisatrice suit le format commun de la spécification
technique TS5 de la Commission (« Common formats and API for Relying Party Registration
information »), **version 1.6.1** (10/11/2026). Ce document dit, champ par champ, d’où DataPass tire
chaque donnée de la fiche. Il ne décrit pas la sérialisation, qui viendra avec l’API publique du
registre.

Le stockage est séparé de l’exposition : une nouvelle version de TS5 se traduit par une migration
de données et un nouveau sérialiseur, pas par une nouvelle saisie, sauf si elle ajoute un champ
obligatoire que seule l’organisation connaît.

Une demande `AuthorizationRequest::RegistreWallet` porte **un service**. Les données de
l’organisation sont donc recopiées dans chaque demande, et les canaux d’assistance, saisis à
l’étape « L’organisation », sont ceux du service.

## Organisation (`WalletRelyingParty`)

| Champ TS5 | Source |
| -- | -- |
| `identifier` | `wallet_organization_identifier` de la demande (voir ci-dessous) |
| `legalPerson.legalName` | `identity_legal_name` (Sirene, copié à la soumission) |
| `country` | `WalletRegistry::COUNTRY_CODE` (`FR`) |
| `isPSB` | `wallet_public_sector?` (lu sur `identity_public_sector`) |
| `email`, `phone`, `infoURI` | `wallet_support_email`, `wallet_support_phone`, `wallet_website_url` |
| `postalAddress` | `wallet_publishable_address` (absente pour un entrepreneur individuel ou une adresse non diffusible) |
| `policy` | `wallet_privacy_policy_url`, avec le type « politique de confidentialité » |
| `tradeName` | Non envoyé : le nom vu par l’utilisateur du wallet est `serviceTradeName`. Repli prévu si l’ANTS en a besoin : la raison sociale |
| `supervisoryAuthority` | `WalletRegistry::SUPERVISORY_AUTHORITY` : la CNIL, joignable par son formulaire de plainte |
| `registryURI` | Adresse de la fiche dans l’API publique du registre (pas encore construite) |
| `createdAt`, `revokedAt` | Dates de l’enregistrement (pas encore construites) |

### L’identifiant de l’organisation

`WalletRegistry::OrganizationIdentifier.for(siren)` rend `FR-SIREN.<siren>` en production et
`FR-SIREN.sandbox.<siren>` dans tous les autres environnements : une organisation de recette ne
peut pas être confondue avec une vraie. Le SIREN est celui de `wallet_siren` : celui de l’identité
Sirene figée à la soumission, à défaut les neuf premiers chiffres du SIRET de l’organisation ; une
organisation sans SIRET n’a pas d’identifiant.

L’interactor `AssignWalletOrganizationIdentifier` l’écrit dans la demande à la soumission
(`SubmitAuthorizationRequest`), **une seule fois** : une resoumission après réouverture garde la
valeur. À la validation, `CreateAuthorization` la recopie avec le reste des données. L’identifiant
figure dans les certificats : le changer imposerait de tous les réémettre.

## Service (`WalletRelyingPartyService`)

| Champ TS5 | Source |
| -- | -- |
| `serviceIdentifier` | `wallet_service_identifier` (figé, unique dans le SIREN) |
| `serviceTradeName` | `wallet_service_name` |
| `srvDescription` | `wallet_service_description`, en français |
| `supportURI`, `email`, `phone` | `wallet_support_url`, `wallet_support_email`, `wallet_support_phone` : un des trois suffit, comme le prévoit TS5 |
| `entitlements` | `wallet_entitlement_uri` (`https://uri.etsi.org/19475/Entitlement/Service_Provider`) ; `wallet_entitlement` garde la clé courte, que les écrans traduisent |
| `isIntermediary` | `wallet_intermediary?` : toujours faux en V1 |
| `intendedUses` | Les utilisations prévues de la demande |
| `status`, `createdAt`, `suspendedAt`, `revokedAt` | Enregistrement issu de la validation (pas encore construit) |

## Utilisation prévue (`IntendedUse`)

| Champ TS5 | Source |
| -- | -- |
| `intendedUseIdentifier` | `identifier` : UUID donné par PostgreSQL à la création, en lecture seule (`attr_readonly`) |
| `purpose` | `purpose`, en français |
| `privacyPolicy` | `effective_privacy_policy_url` : la politique propre à l’utilisation, sinon celle de l’organisation. Toujours présente, TS5 l’exige |
| `createdAt` | `start_date` |
| `revokedAt` | `validity_end_date` : `revoked_at` si l’utilisation a été révoquée, sinon `end_date` |
| `credentials` | `credentials` (voir ci-dessous) |

Une utilisation révoquée (`revoke!`) garde ses données, comme TS5 le demande. Le parcours de saisie
ne révoque pas encore : retirer une utilisation la supprime, ce qui ne vaut que pour un brouillon.

À traiter avec le parcours de révocation : `active_wallet_intended_uses` ne distingue pas les
utilisations révoquées, et `period_valid` refuse à la resoumission une utilisation inscrite dont la
date de début est passée.

### Les attestations demandées

Une attestation est déclarée dans **chacun des formats que propose son rulebook** : un `Credential`
par format, avec les mêmes données sous le chemin propre au format
(`WalletRegistry::RulebookFormat::SdJwt`, `dc+sd-jwt` et `vct_values` ;
`WalletRegistry::RulebookFormat::Mdoc`, `mso_mdoc` et `doctype_value`). Un format où aucune donnée
cochée n’a de chemin est omis.

Les formats et les chemins sont lus dans le catalogue, sans copie : une version d’un rulebook
demandée par une utilisation prévue ne change plus (`WalletRegistry::FrozenOnceRequested`,
`registre_wallet_referentiel_attestations.md`). Ce que l’organisation a coché à l’écran, ce que
la fiche publie et ce que le catalogue contient sont donc toujours les mêmes. Une correction du
catalogue passe par une nouvelle version, que l’organisation choisit pour sa propre utilisation.

Une utilisation inscrite reste sur sa version, même quand le catalogue la retire du choix des
nouvelles demandes ; un brouillon aussi.

## Hors de la fiche

| Donnée | Où elle sera traitée |
| -- | -- |
| CSR du certificat d’accès | Dépôt après la soumission |
| Certificats reçus de l’ANTS (accès, enregistrement en JWT et en CWT) et leurs identifiants | Client de l’API de l’ANTS |
| `registrySequence`, `submittedBy`, date de vérification | Client de l’API de l’ANTS, inscription au registre |
