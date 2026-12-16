# DPP-293: wallet registry verifier role

> **Superseded in part (2026-11-26).** The wildcard exclusion and per-definition `role_types` were dropped. `verifier` is only valid as `dinum:registre_wallet:verifier`, and approve, refuse and request changes on the registry require it. See PR #1887 and the DPP-293 comment thread.

## Goal

A DataPass admin can give and remove the « Vérificateur » role on the wallet registry. Only people holding it can open the registry page and, later, verify requests.

## Base

- Branch: `feature/dpp-293-us-attribuer-le-role-de-verificateur-du`
- Stacked on `feature/dpp-206-us-se-connecter-avec-proconnect-et-demarrer`, which declares `registre_wallet`.

## Role rules

The role string is `dinum:registre_wallet:verifier`.

1. `verifier` is added to `User::ROLES`. It implies no other role in `RoleHierarchy`, and no role implies it.
2. A definition declares the role types it accepts, through a new `role_types` attribute of `AuthorizationDefinition`. The default is `reporter`, `instructor`, `manager`, `developer`. `registre_wallet.yml` declares `verifier` only.
3. Wildcard roles skip any definition that does not accept the instruction roles, so `dinum:*:<role>` never covers the registry. Wildcards keep working for all other services.
4. `ParsedRole.valid?` rejects a role type the definition does not accept (`dinum:registre_wallet:instructor`, `dinum:api_entreprise:verifier`) and any `*:verifier` wildcard.
5. An invalid pair grants nothing, even if it is already stored.
6. `User#verifier?` is true only with the exact role string. Admins get no bypass.

Rules 3 and 5 apply to both sides of role resolution:

- in memory: `RoleSet#covers?` and `RoleSet#definition_ids`;
- in queries: `User.with_any_role_on`, `User.with_role_for_definition` (which selects email recipients) and the `api_role` ransacker.

`User.with_role_for_provider` filters by provider, not by service, so it does not change.

## « Gestion des droits »

- `Rights::AdminAuthority` allows `verifier`. `Rights::ManagerAuthority` does not, and its managed definitions no longer include the registry, even for a `dinum:*:manager`. A manager editing or removing someone's rights therefore leaves the verifier role in place.
- `Instruction::RightValidator` rejects a scope and role pair the definition does not accept, with an error message in the form. The check is server side only: the two lists are not filtered with JavaScript.
- The screen shows « Vérificateur »: select option, badge (`Atoms::ColorBadgeComponent`) and help text. The option and help text appear in the admin area only.
- « Utilisateurs avec rôles » follows the same rules through `ParsedRole.valid?`.
- Unknown accounts are already rejected (RG8), and each change already creates an `AdminEvent` with its author, date, and roles before and after (RG5). Both get tests for this role.

## Registry page

- Route: `/verification/registre-wallet`, in a `verification` namespace.
- Authorization: a Pundit policy checked in the controller, based on `verifier?`.
- Content: a « Demandes d’enregistrement » heading, with no list and no claim that no request is waiting.
- Navigation: a « Vérification » header link, shown only to verifiers. A person with no instruction role does not see the instruction link.
- Removal: roles are read on each request, so access ends on the next one (RG6).
- Refusal: redirect to the user’s dashboard with the usual error message, until the prototype’s access denied page is available.

## Seeds

- `all_manager_roles` skips definitions that do not accept `manager`.
- New account `verificateur-wallet@yopmail.com`, with the verifier role only.

## Tests

Written first, in this order:

1. Role rules: parsing, in-memory checks and user queries, including `dinum:*` for each of the four role types.
2. Authorities, form validation and the rights components.
3. Cucumber: an admin gives and removes the role; a manager with `dinum:*` is not offered the registry; page access and refusal.

Non-regression: API Entreprise roles are assigned and used as before (CA8), and a verifier receives no instruction email (RG7).

The accessibility audit runs on the changed screens (CA7). Any new ViewComponent gets a preview.

## Not fully met

| Criterion | Gap |
|---|---|
| CA1 | « Enregistrements » comes with DPP-317. The request list comes with DPP-243. To be agreed with the PO. |
| CA2 | Access removal is covered. Keeping past decisions in the history depends on DPP-271 and the decision tickets: no decision exists yet. |
| CA5 | Access is refused, but without the prototype’s page. |
| CA6 | Actions are recorded, but no screen shows them. To be confirmed with the PO. |

## Left unchanged

- Admins pass reporter checks without any role on a service, so they may still read registry requests in the instruction area. If the PO reads RG3 or RG4 as forbidding this, the design changes.
- Removing wildcard roles altogether is separate work. The production replacement script for the three `dinum:*:reporter` holders runs later and is not part of this branch.

## Risk

PR #1759 rewrites the rights screens, authorities and policies, and gives admins `*:*:*` in the authority layer. Whichever merges second must keep the registry out of wildcards and keep `verifier` limited to admins.
