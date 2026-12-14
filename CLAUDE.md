# DataPass Development Guide

## Build/Test/Lint Commands

**IMPORTANT**: This project supports both Docker and non-Docker environments.

### With Docker (recommended)
Always use `make` commands - they handle Docker setup including Chrome for tests:
- Run server: `make up`
- Run all tests: **`make tests`**
- Run specific test: `make tests spec/path/to/file_spec.rb:LINE_NUMBER`
- Run E2E tests: `make e2e` or `make e2e features/path/to/file.feature:LINE_NUMBER`
- Run linter: `make fix-lint` (this fixes autocorrectable issues right away)
- JS linting: `make js-lint`

If a Docker command fails with missing dependencies (gems, packages, etc.), run `make build` to rebuild the image, then retry.

### Without Docker (local development)
If the user is NOT using Docker, you can use these commands directly:
- Run server: `bin/local_run.sh`
- Run all tests: `bundle exec rspec`
- Run specific test: `bundle exec rspec spec/path/to/file_spec.rb:LINE_NUMBER`
- Run E2E tests: `bundle exec cucumber features/path/to/file.feature:LINE_NUMBER`
- Run linter: `bundle exec rubocop`
- Fix linting issues: `bundle exec rubocop -A`
- JS linting: `standard app/javascript`

**Ask the user which environment they're using if unclear**, or check for running Docker containers.

## Code Style Guidelines

- Ruby version: see `.ruby-version`
- Uses Ruby on Rails conventions
- String literals: single quotes preferred (`'string'`)
- Maximum method length: 15 lines
- Class length: max 150 lines
- Indentation: 2 spaces
- Naming: snake_case for methods/variables, CamelCase for classes
- Controllers should be RESTful when possible
- JavaScript follows StandardJS conventions
- Always use inline modules for namespacing : `class A::B::C` instead of `module
    A; module B; class C`
- When creating components, always create a preview within
    `spec/components/previews`
- Do not use FactoryBot within components previews, use real objects, you can
    find actual objects within seeds.
- DO NOT use comments, use meaningful variables and methods names
- All files should end with a newline
- Use typographic apostrophe (’) instead of straight single quote (') in all text content, including test files — never normalize ’ to ' when editing or reading tests
- Use french quotes (« ») instead of double quotes (") within text content

## Testing Guidelines

- Use RSpec expectations syntax for tests
- Test files should follow the same structure as the application
- Do not test associations and validations directly, focus on behavior
- Never use controller specs if you can use cucumber features, if controller
  specs are needed, check if you can create organizers or services to
  handle the logic

## Implementation Guidelines

- Always implement features in the following order:
  1. Implement models and their tests
  2. Implement services (preferably organizers) and their tests
  3. Implement controllers with their views
  4. Implement cucumnber features

  At each step, ensure that the tests pass before moving to the next step.

- You can ask questions about the instructions if it not clear enough or if
  you think it will help me deepen my thinking.
- Use TDD, refactor your code after each test. Use `rubocop` to check you
  code style. Make it consistent with the rest of the codebase.
- Be sure that rubocop passes before stopping your work.
- Be sure that tests you introduce pass before stopping your work.
- Authorization should be done in the controller, not in the model/services.
- Check docs/ for technical documentation if needed.
- When touching the API (endpoints, payloads, événements webhooks, scopes,
  politique de retry, etc.), iterate on the relevant files under `docs/` and on
  the tutorials (`docs/developers/tutorials/` + `app/views/developers/tutorials/`)
  so docs et tutos remain consistent with the code.
- For building forms use DSFRFormBuilder
- Components are documented here
    https://www.systeme-de-design.gouv.fr/version-courante/fr/composants

## Scope Migrations

When a scope value needs to be renamed (or split into multiple scopes) across `AuthorizationRequest` and `Authorization` records, use `ScopeMigrationService` (`app/services/scope_migration_service.rb`).

```ruby
# In the migration:
def service
  ScopeMigrationService.new(
    'AuthorizationRequest::MyAPI',        # or an array of types
    'old_scope' => 'new_scope',           # 1-to-1 rename
    # or:
    'old_scope' => %w[new_a new_b],       # 1-to-many split
  )
end

def up   = service.up
def down = service.down
```

`down` applies the reversed mapping. Specs live in
`spec/services/scope_migration_service_spec.rb`.

When a new scope must be added to records that already carry related scopes,
without removing any, use `ScopeBackfillService`
(`app/services/scope_backfill_service.rb`), whose `down` removes the scope:

```ruby
ScopeBackfillService.new(
  %w[AuthorizationRequest::MyAPI],
  added_scope: 'new_scope',
  when_any_of: %w[existing_scope_a existing_scope_b]
)
```

Both are thin facades over `ScopeRewriter` (`app/services/scope_rewriter.rb`),
which any other scope transformation should go through:

```ruby
ScopeRewriter.new(%w[AuthorizationRequest::MyAPI])
  .rewrite(when_any_of: %w[trigger_scope]) { |scopes| scopes - %w[dropped_scope] }
```

It selects `AuthorizationRequest` and `Authorization` records of the given
types carrying any trigger scope, and for each one:

- writes the transformed scopes like a normal save (sorted array without
  blanks, serialized by hstore), so `ReopeningChangesChecker`, which compares
  raw values, does not see an untouched reopening as modified;
- on requests, adds a changelog without event, built from the scopes of the
  last changelog carrying some (not the current scopes, which may hold an
  unsubmitted change of the applicant), so the next submission does not
  attribute the rewrite to the applicant. Without event, it stays out of the
  history.

Never write scopes with `update_column` and `to_json` by hand.

## Worktrees

Multiple worktrees can run simultaneously with isolated databases and ports.
Each worktree has a `.env.local` (gitignored) setting `DATABASE_DEVELOPMENT_NAME`,
`DATABASE_TEST_NAME`, `PORT`, and `ACTION_CABLE_CHANNEL_PREFIX`.
Redis is shared across worktrees.

- Create a new worktree: `bin/worktree-build <folder> <branch> [port]`
- Reconfigure an existing worktree: `bin/worktree-build --setup-only <folder> [port]`

## Sandbox recette

Build recette branches with `bin/build-recette` (usage: `bin/build-recette`
without arguments), never by hand: it only merges pushed branches, stops at the
first conflict, and creates a new dated branch each time, so it never
force-pushes. Process: "Recetter plusieurs branches en même temps" in
`CONTRIBUTING.md`.

## Local Authentication

In development, ProConnect authentication can be bypassed by visiting:

```
/local-sign-in?email=EMAIL
```

Available test accounts (full list with roles in `app/lib/seeds/test_accounts.rb`):
- `dem-commune@yopmail.com` — demandeur de référence, organisation commune (Ville de Clamart) ; porte uniquement les 16 situations « Référence — », numérotées 1 à 16 (`app/lib/seeds/dem_commune_reference_requests.rb`)
- `dem-historique@yopmail.com` — demandes historiques des seeds (Clamart) ; `dem-stats@yopmail.com` — volume de la page de statistiques, à ne pas utiliser en recette
- `admin-instructeur@yopmail.com` — admin and manager on all authorization requests
- `instructeur-apie@yopmail.com` — instructeur API Entreprise ; `dev-apie@yopmail.com` owns the seeded OAuth application ; `dev-multi-fd@yopmail.com` est développeur sur deux fournisseurs de données (DINUM et CNAM) et possède une application OAuth seedée pour tester les droits API sur `/admin/acces-api`
- `dem-editeur@yopmail.com` — demandeuse rattachée à une entreprise privée (MGDIS, `32816124500027`, seedée avec sa fixture INSEE) : compte dirigeant de référence pour recetter la certification dirigeant ProConnect. `/local-sign-in` ne donne pas le statut de dirigeant, qui vient de l’`acr` renvoyé par ProConnect (`docs/technique/insee_coupure_et_rattrapage.md`)
- `dem-departement@yopmail.com` — demandeur rattaché à une collectivité département (Département du Rhône). Sert à tester le bloc CNOUS « Boursiers » en mode périmètre automatique avec appel à l’API Géo (dérivation commune → département). Le type d’habilitation `Boursiers` (slug `boursiers-dyn`) est seedé avec le bloc `cnous_data_extraction_criteria` : démarrer une demande via `/demandes/boursiers_dyn/nouveau`.
- Comptes de recette du registre wallet (`app/lib/seeds/wallet_registry_test_accounts.rb`), tous rattachés et vérifiés sauf mention contraire. Les organisations créées pour eux portent des SIRET fictifs, y compris l’annexe de Clamart (vrai SIREN, NIC inventé) :
  - `dem-dirigeant@yopmail.com` : dirigeant certifié de MGDIS (organisation courante), rattaché sans certification à une seconde entreprise privée (`99900003000018`) ;
  - `dem-nd-sans-adresse@yopmail.com` et `dem-nd-avec-adresse@yopmail.com` : dirigeants certifiés d’entrepreneurs individuels non diffusibles (`99900001000010`, adresse non diffusée ; `99900002000019`, adresse connue) ;
  - `dem-epic@yopmail.com` (catégorie juridique 4110, `99900005000016`) et `dem-caisse@yopmail.com` (8110, `99900007000014`) : agents d’organismes classés publics ;
  - `dem-clamart-annexe@yopmail.com` : agent d’un autre établissement actif de Clamart (`21920023599990`) ;
  - `dem-secteur-inconnu@yopmail.com` : organisation sans fiche INSEE (`99900004000017`, ajouté par les seeds au réglage `insee_skipped_identifiers`) ;
  - `dem-clamart-non-verifie@yopmail.com` : membre de Clamart, rattachement non vérifié ;
  - `manager-wallet@yopmail.com` : DINUM, rôle `dinum:registre_wallet:manager`.

#### Protection par token (staging & sandbox)

Sur **staging** et **sandbox**, `local-sign-in` est protégé par un token secret (défense contre les abus,
cf. DP-1855). Il faut ajouter `&token=<secret>` à l’URL. Les tokens vivent dans les credentials chiffrées de
l’environnement (`config/credentials/#{env}.yml.enc`, clé `local_sign_in_tokens`), sous forme d’un
**dictionnaire nommé par fournisseur de données** — chaque FD a son propre token, révocable
individuellement :

```yaml
local_sign_in_tokens:
  dgfip: "…"
  api_entreprise: "…"
  yeswehack: "…"
```

N’importe quel token valide déverrouille l’accès ; le fournisseur utilisé est journalisé
(`[local-sign-in] accès via le token « <fd> » — email=… ip=…`). Le token est ensuite mémorisé dans un
cookie signé (30 jours) : une fois fourni une première fois, les liens suivants fonctionnent sans le
repréciser. En **production** l’endpoint n’existe pas ; seuls **`development` et `test`** restent
ouverts tant qu’aucun token n’est présent dans leurs credentials. Tout autre environnement
(staging, sandbox, review app…) exige un token valide : si la clé `local_sign_in_tokens` est absente
ou mal formée, l’accès est **refusé**, jamais réouvert.

Mode opératoire ops (ajouter / révoquer un token par FD, vérifier les accès) :
[`docs/technique/tokens_local_sign_in.md`](docs/technique/tokens_local_sign_in.md).

Pour tester la protection en local : `bin/rails credentials:edit --environment development` puis ajouter
un `local_sign_in_tokens: { test: <valeur> }`. Dès qu’un token est présent, `/local-sign-in?email=…` exige
`&token=<valeur>` ; retirer la clé rétablit le bypass ouvert.

### Quick sign-in links

**Local** (http://localhost:3000) (always check the port in your `.env.local`):
- [dem-commune@yopmail.com](http://localhost:3000/local-sign-in?email=dem-commune@yopmail.com)
- [admin-instructeur@yopmail.com](http://localhost:3000/local-sign-in?email=admin-instructeur@yopmail.com)
- [dem-departement@yopmail.com](http://localhost:3000/local-sign-in?email=dem-departement@yopmail.com)

**Sandbox** (https://sandbox.datapass.api.gouv.fr) — token requis, ajouter `&token=VOTRE_TOKEN` :
- [dem-commune@yopmail.com](https://sandbox.datapass.api.gouv.fr/local-sign-in?email=dem-commune@yopmail.com&token=VOTRE_TOKEN)
- [admin-instructeur@yopmail.com](https://sandbox.datapass.api.gouv.fr/local-sign-in?email=admin-instructeur@yopmail.com&token=VOTRE_TOKEN)
- [dem-departement@yopmail.com](https://sandbox.datapass.api.gouv.fr/local-sign-in?email=dem-departement@yopmail.com&token=VOTRE_TOKEN)

**Staging** (https://staging.datapass.api.gouv.fr) — token requis, ajouter `&token=VOTRE_TOKEN` :
(staging n’est pas reseedé : il garde les anciens comptes)
- [user@yopmail.com](https://staging.datapass.api.gouv.fr/local-sign-in?email=user@yopmail.com&token=VOTRE_TOKEN)
- [datapass@yopmail.com](https://staging.datapass.api.gouv.fr/local-sign-in?email=datapass@yopmail.com&token=VOTRE_TOKEN)
- [departement@yopmail.com](https://staging.datapass.api.gouv.fr/local-sign-in?email=departement@yopmail.com&token=VOTRE_TOKEN)

## Git

- When you move files, use `git mv` to keep history.
- No `Co-Authored-By` trailer in commits.

## Pull requests

Team process is documented in `CONTRIBUTING.md` — read it when a rule here is
ambiguous. The rules below are the ones you apply yourself:

- Every change maps to a Linear ticket, whatever its size.
- Name the branch using the branch name of the Linear ticket.
- When opening a PR, fill in every section of
  `.github/PULL_REQUEST_TEMPLATE.md`. `gh pr create --body` bypasses the
  template, so read the file and reproduce its sections.
- Write two test protocols: a "Comment tester" in the PR description for
  developers (commands, seeds, test accounts), and another one as a Linear
  comment for the PO, written for a non-developer.
- Before moving a ticket to Review PO/UX: the branch is deployed on sandbox by
  a developer, through the shared recette branch (see "Recetter plusieurs
  branches en même temps" in `CONTRIBUTING.md`). Never trigger the deployment
  yourself. Prepare the test data as a script in `db/seeds/sandbox/` (one file
  per ticket, replayed after the seeds by `Seeds::Sandbox` on every sandbox
  deployment and on `db:seed:replant`), and list in the Linear comment which
  record (request number, name) illustrates which case.
- Never merge a pull request yourself. A developer merges it once the PO has
  approved it at the end of Review PO/UX, even when it is already approved by a
  developer.
- Run the accessibility audit on anything that touches the front-end, before
  the PR leaves draft.

## ViewComponents Guidelines

- **Creating a ViewComponent**: consult `.claude/skills/component-creation/SKILL.md`
  - Follow Atomic Design Pattern (atoms/molecules/organisms/dsfr)
  - Use DSFR components and helpers when available
  - Create previews with real objects from seeds (NOT FactoryBot)
- **Using DSFR without ViewComponent**: consult `.claude/skills/dsfr-skill/skills/dsfr-skill/SKILL.md`
  - 23 composants documentés avec HTML, CSS, accessibilité RGAA et exemples
- Respect RGAA accessibility guidelines in all cases
