# Wallet Registry Verifier Role Implementation Plan

> **Superseded in part (2026-11-26).** The wildcard exclusion and per-definition `role_types` were dropped. `verifier` is only valid as `dinum:registre_wallet:verifier`, and approve, refuse and request changes on the registry require it. See PR #1887 and the DPP-293 comment thread.

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Admins can give and remove `dinum:registre_wallet:verifier`, and only its holders open the registry page.

**Architecture:** Each `AuthorizationDefinition` declares the role types it accepts. A definition that does not accept all instruction roles is skipped by `provider:*:role` wildcards, in memory and in SQL. The rights screens and a minimal Pundit-protected page build on that.

**Tech Stack:** Rails, Pundit, ViewComponent, DSFR, RSpec, Cucumber.

**Spec:** `docs/superpowers/specs/2026-11-26-dpp-293-wallet-verifier-role-design.md`

## Global Constraints

- Single quotes in Ruby, methods of 15 lines at most, inline class namespacing, no comments, newline at end of file.
- Typographic apostrophe (’) and French quotes (« ») in all text.
- Never run the full suite or a whole test directory: only the files listed in each step.
- Never stage anything under `docs/superpowers/`. Always `git add` explicit paths.
- No `Co-Authored-By` trailer and no session URL in commits. No push.
- Authorization lives in controllers and policies.

## Setup

- [ ] Create the branch on top of DPP-206:

```bash
git fetch origin
git switch --no-track -c feature/dpp-293-us-attribuer-le-role-de-verificateur-du origin/feature/dpp-206-us-se-connecter-avec-proconnect-et-demarrer
```

- [ ] The local Ruby misses some gems; they were installed in the session scratchpad. In each shell:

```bash
S=/tmp/claude-1000/-home-zerh-Projects-dinum-data-pass/042b52fd-9fec-4a45-811c-77d973476394/scratchpad
export BUNDLE_PATH=$S/bundle BUNDLE_APP_CONFIG=$S/bundle-config BUNDLE_FROZEN=true
bundle install
bin/rails db:test:prepare
```

Expected: `bundle install` succeeds and `git status` shows no change to `Gemfile.lock` or `db/schema.rb`.

---

### Task 1: Role rules in memory

**Files:**
- Modify: `app/models/authorization_definition.rb`, `config/authorization_definitions/registre_wallet.yml`, `app/models/user.rb:7`, `app/models/role_hierarchy.rb`, `app/models/parsed_role.rb`, `app/models/role_set.rb`, `app/models/concerns/user_roles.rb`, `spec/factories/users.rb`
- Test: `spec/models/wallet_verifier_role_spec.rb` (create)

**Interfaces produced:**
- `AuthorizationDefinition::INSTRUCTION_ROLE_TYPES`, `#role_types`, `#accepts_role_type?(type)`, `#covered_by_fd_wildcard?`, `#role_strings_for(types) -> Array<String>`
- `AuthorizationDefinition.covered_by_fd_wildcard(provider_slug) -> Array`, `.unavailable_role_pairs -> Set<[definition_id, role_type]>`
- `ParsedRole#grantable?(unavailable_pairs)`
- `UserRoles::WALLET_REGISTRY_VERIFIER_ROLE`, `User#verifier?`
- Factory trait `:wallet_verifier`

- [ ] **Step 1: Write the failing spec**

```ruby
require 'rails_helper'

RSpec.describe 'Wallet registry verifier role' do
  let(:instruction_role_types) { %w[reporter instructor manager developer] }

  def user_with(*roles)
    build(:user, roles:)
  end

  describe 'accepted role types' do
    it 'limits the registry to the verifier role' do
      expect(AuthorizationDefinition.find('registre_wallet').role_types).to eq(%w[verifier])
    end

    it 'keeps the instruction roles on other definitions' do
      expect(AuthorizationDefinition.find('api_entreprise').role_types).to eq(instruction_role_types)
    end
  end

  describe ParsedRole, '.valid?' do
    it 'accepts the verifier role on the registry' do
      expect(described_class.valid?('dinum:registre_wallet:verifier')).to be true
    end

    it 'rejects an instruction role on the registry' do
      instruction_role_types.each do |role_type|
        expect(described_class.valid?("dinum:registre_wallet:#{role_type}")).to be false
      end
    end

    it 'rejects the verifier role elsewhere and as a wildcard' do
      expect(described_class.valid?('dinum:api_entreprise:verifier')).to be false
      expect(described_class.valid?('dinum:*:verifier')).to be false
    end

    it 'still accepts instruction wildcards' do
      instruction_role_types.each do |role_type|
        expect(described_class.valid?("dinum:*:#{role_type}")).to be true
      end
    end
  end

  describe 'wildcard roles' do
    it 'never cover the registry' do
      instruction_role_types.each do |role_type|
        user = user_with("dinum:*:#{role_type}")

        expect(user.definition_ids_for(role_type)).not_to include('registre_wallet')
        expect(user.roles_for(role_type).covers?('registre_wallet')).to be false
      end
    end

    it 'still cover the other services of the provider' do
      expect(user_with('dinum:*:instructor').instructor?('api_entreprise')).to be true
    end

    it 'do not let a manager manage the registry' do
      manager = user_with('dinum:*:manager')

      expect(manager.manages_role?('dinum:registre_wallet:instructor')).to be false
      expect(manager.manages_role?('dinum:api_entreprise:instructor')).to be true
    end
  end

  describe 'a stored invalid pair' do
    it 'grants nothing' do
      user = user_with('dinum:registre_wallet:instructor', 'dinum:api_entreprise:verifier', 'dinum:*:verifier')

      expect(user.reporter?).to be false
      expect(user.instructor?('registre_wallet')).to be false
      expect(user.verifier?).to be false
    end
  end

  describe User, '#verifier?' do
    it 'is true with the exact role' do
      expect(create(:user, :wallet_verifier).verifier?).to be true
    end

    it 'gives no instruction right' do
      verifier = user_with('dinum:registre_wallet:verifier')

      expect(verifier.reporter?).to be false
      expect(verifier.developer?).to be false
    end

    it 'is false for an admin without the role' do
      expect(user_with('admin').verifier?).to be false
    end
  end
end
```

- [ ] **Step 2: Run it and check it fails**

Run: `bundle exec rspec spec/models/wallet_verifier_role_spec.rb`
Expected: FAIL (`undefined method 'role_types'`, missing trait `wallet_verifier`).

- [ ] **Step 3: Declare accepted role types**

In `app/models/authorization_definition.rb`, add below `FEATURES_DEFAULTS`:

```ruby
  INSTRUCTION_ROLE_TYPES = %w[reporter instructor manager developer].freeze
```

Add `role_types` to `CONFIGURATION_ATTRIBUTES`:

```ruby
  CONFIGURATION_ATTRIBUTES = %i[
    name description link cgu_link access_link support_email public kind
    startable_by_applicant unique feature_flag applicant_eligibility role_types
  ].freeze
```

Add `:role_types` to the existing `attr_writer` list, then add these methods before `def name_with_stage`:

```ruby
  def self.covered_by_fd_wildcard(provider_slug)
    all.select { |definition| definition.provider_slug == provider_slug && definition.covered_by_fd_wildcard? }
  end

  def self.unavailable_role_pairs
    all.flat_map { |definition| [definition.id].product(User::ROLES - definition.role_types) }.to_set
  end

  def role_types
    value_or_default(@role_types, INSTRUCTION_ROLE_TYPES)
  end

  def accepts_role_type?(role_type)
    role_types.include?(role_type.to_s)
  end

  def covered_by_fd_wildcard?
    (INSTRUCTION_ROLE_TYPES - role_types).empty?
  end

  def role_strings_for(requested_role_types)
    scopes = ["#{provider_slug}:#{id}"]
    scopes << "#{provider_slug}:*" if covered_by_fd_wildcard?

    scopes.product(requested_role_types.map(&:to_s) & role_types).map { |parts| parts.join(':') }
  end
```

In `config/authorization_definitions/registre_wallet.yml`, add below `unique: false`:

```yaml
  role_types:
    - verifier
```

- [ ] **Step 4: Add the role type**

`app/models/user.rb`:

```ruby
  ROLES = %w[reporter instructor manager developer verifier].freeze
```

`app/models/role_hierarchy.rb`, add to `IMPLIES`:

```ruby
    verifier: [],
```

`app/models/parsed_role.rb`: replace `valid?` and `valid_definition?`, and add `grantable?`:

```ruby
  def self.valid?(role_string)
    parsed = parse(role_string)
    return false unless parsed.role
    return true if parsed.admin?
    return false unless User::ROLES.include?(parsed.role)

    parsed.valid_definition? && parsed.grantable?(AuthorizationDefinition.unavailable_role_pairs)
  end

  def grantable?(unavailable_pairs)
    return AuthorizationDefinition::INSTRUCTION_ROLE_TYPES.include?(role) if fd_level?

    unavailable_pairs.exclude?([definition_id, role])
  end

  def valid_definition?
    return AuthorizationDefinition.covered_by_fd_wildcard(provider_slug).any? if fd_level?

    self.class.resolve_provider_slug(definition_id) == provider_slug
  end
```

`app/models/role_set.rb`: replace everything from `initialize` to the end of `definition_ids`:

```ruby
  def initialize(roles_array, kind)
    qualifying = RoleHierarchy.qualifying_roles(kind)
    unavailable_pairs = AuthorizationDefinition.unavailable_role_pairs

    @roles = roles_array.filter_map do |r|
      parsed = ParsedRole.parse(r)
      parsed if qualifying.include?(parsed.role) && parsed.grantable?(unavailable_pairs)
    end
  end

  def covers?(definition_id = nil)
    return @roles.any? unless definition_id

    covered_definition_ids.include?(definition_id.to_s)
  end

  delegate :any?, to: :@roles

  def provider_slugs
    @roles.filter_map(&:provider_slug).uniq
  end

  def definition_ids
    @definition_ids ||= covered_definition_ids
  end
```

and add at the bottom of the class:

```ruby
  private

  def covered_definition_ids
    @roles.flat_map { |parsed|
      next [parsed.definition_id] unless parsed.fd_level?

      AuthorizationDefinition.covered_by_fd_wildcard(parsed.provider_slug).map(&:id)
    }.uniq
  end
```

`app/models/concerns/user_roles.rb`: add below `extend ActiveSupport::Concern`:

```ruby
  WALLET_REGISTRY_VERIFIER_ROLE = 'dinum:registre_wallet:verifier'.freeze
```

and below `developer?`:

```ruby
  def verifier?
    roles.include?(WALLET_REGISTRY_VERIFIER_ROLE)
  end
```

`spec/factories/users.rb`: add above `trait :admin`:

```ruby
    trait :wallet_verifier do
      after(:build) { |user| user.grant_role(:verifier, 'registre_wallet') }
    end
```

- [ ] **Step 5: Run the specs**

Run: `bundle exec rspec spec/models/wallet_verifier_role_spec.rb spec/models/role_set_spec.rb spec/models/parsed_role_spec.rb spec/models/role_hierarchy_spec.rb spec/models/concerns/user_roles_spec.rb spec/models/authorization_definition_spec.rb`
Expected: PASS.

- [ ] **Step 6: Lint and commit**

```bash
bundle exec rubocop app/models spec/models/wallet_verifier_role_spec.rb spec/factories/users.rb
git add app/models config/authorization_definitions/registre_wallet.yml spec/factories/users.rb spec/models/wallet_verifier_role_spec.rb
git commit -m 'Réserve le registre wallet au rôle de vérificateur' -m 'Le registre est déclaré sous le fournisseur dinum : sans règle propre, tout rôle dinum:* aurait permis de le consulter, voire d’y nommer des personnes. La vérification d’identité doit être réservée aux personnes désignées. Chaque définition déclare donc les rôles qu’elle accepte, plutôt que de déplacer le registre chez un fournisseur à part, où un rôle sur tous ses services poserait le même problème.'
```

---

### Task 2: Role rules in queries

**Files:**
- Modify: `app/models/user.rb:70-88` and `api_role_ransacker_sql` / `api_role_fd_expansion_sql`
- Test: `spec/models/wallet_verifier_role_queries_spec.rb` (create)

**Interfaces consumed:** `role_strings_for`, `covered_by_fd_wildcard?`, `unavailable_role_pairs` from Task 1.

- [ ] **Step 1: Write the failing spec**

```ruby
require 'rails_helper'

RSpec.describe User, 'queries and the wallet registry' do
  let!(:wildcard_manager) { create(:user, roles: ['dinum:*:manager']) }
  let!(:wildcard_reporter) { create(:user, roles: ['dinum:*:reporter']) }
  let!(:verifier) { create(:user, :wallet_verifier) }
  let!(:invalid_holder) { create(:user, roles: ['dinum:registre_wallet:instructor']) }
  let(:registry) { AuthorizationDefinition.find('registre_wallet') }

  it 'selects no instruction recipient on the registry' do
    expect(registry.instructors_or_reporters).to be_empty
  end

  it 'keeps wildcard holders as recipients on other services' do
    expect(AuthorizationDefinition.find('api_entreprise').instructors_or_reporters).to contain_exactly(wildcard_manager, wildcard_reporter)
  end

  it 'finds only verifiers among the people with a role on the registry' do
    expect(described_class.with_any_role_on('registre_wallet')).to contain_exactly(verifier)
  end

  it 'filters the api_role search with the same rules' do
    found = described_class.ransack(api_role_cont: 'registre_wallet').result

    expect(found).to contain_exactly(verifier)
  end
end
```

- [ ] **Step 2: Run it and check it fails**

Run: `bundle exec rspec spec/models/wallet_verifier_role_queries_spec.rb`
Expected: FAIL, wildcard and invalid holders are returned.

- [ ] **Step 3: Rewrite the two scopes**

```ruby
  scope :with_any_role_on, lambda { |definition_ids|
    ids = Array(definition_ids)
    next none if ids.empty?

    with_role_matching(AuthorizationDefinition.where(id: ids).flat_map { |ad| ad.role_strings_for(ROLES) })
  }

  scope :with_role_for_definition, lambda { |definition_id, kind|
    definition = AuthorizationDefinition.find_by(id: definition_id)
    next none unless definition

    with_role_matching(definition.role_strings_for(RoleHierarchy.qualifying_roles(kind)))
  }
```

- [ ] **Step 4: Rewrite the ransacker SQL**

```ruby
  def self.api_role_ransacker_sql
    <<~SQL.squish
      COALESCE(
        (SELECT string_agg(DISTINCT def_id, ',') FROM (
          SELECT split_part(elem, ':', 2) AS def_id
          FROM unnest(users.roles) AS elem
          WHERE elem ~ '^[^:]+:[^:]+:[^:]+$' AND split_part(elem, ':', 2) <> '*'
            AND concat(split_part(elem, ':', 2), ':', split_part(elem, ':', 3)) NOT IN (#{unavailable_role_pairs_sql})
          #{api_role_fd_expansion_sql}
        ) expanded),
        ''
      )
    SQL
  end

  def self.unavailable_role_pairs_sql
    AuthorizationDefinition.unavailable_role_pairs.map { |pair| connection.quote(pair.join(':')) }.join(', ')
  end

  def self.api_role_fd_expansion_sql
    values = fd_wildcard_values_sql
    return '' if values.blank?

    <<~SQL.squish
      UNION
      SELECT ad_map.def_id
      FROM unnest(users.roles) AS elem
      JOIN (VALUES #{values}) AS ad_map(def_id, provider_slug)
        ON ad_map.provider_slug = split_part(elem, ':', 1)
      WHERE split_part(elem, ':', 2) = '*'
        AND split_part(elem, ':', 3) IN (#{AuthorizationDefinition::INSTRUCTION_ROLE_TYPES.map { |type| connection.quote(type) }.join(', ')})
    SQL
  end

  def self.fd_wildcard_values_sql
    AuthorizationDefinition.all
      .select { |ad| ad.provider_slug && ad.covered_by_fd_wildcard? }
      .map { |ad| "(#{connection.quote(ad.id)}, #{connection.quote(ad.provider_slug)})" }
      .join(', ')
  end
```

- [ ] **Step 5: Run the specs**

Run: `bundle exec rspec spec/models/wallet_verifier_role_queries_spec.rb spec/models/user_spec.rb`
Expected: PASS.

- [ ] **Step 6: Lint and commit**

```bash
bundle exec rubocop app/models/user.rb spec/models/wallet_verifier_role_queries_spec.rb
git add app/models/user.rb spec/models/wallet_verifier_role_queries_spec.rb
git commit -m 'Applique les règles du registre aux recherches d’utilisateurs' -m 'Les destinataires des courriels d’instruction sont choisis par requête SQL : sans les mêmes règles qu’en mémoire, les titulaires d’un rôle dinum:* auraient reçu des courriels sur des demandes du registre qu’ils ne peuvent pas ouvrir.'
```

---

### Task 3: « Gestion des droits »

**Files:**
- Modify: `app/models/rights/admin_authority.rb:2`, `app/models/instruction/right_validator.rb`, `config/locales/activerecord.fr.yml`, `config/locales/instruction.fr.yml`, `app/components/atoms/color_badge_component.rb`, `app/views/instruction/user_rights/_roles_help.html.erb:9`
- Test: `spec/models/rights/admin_authority_spec.rb`, `spec/forms/instruction/user_right_form_spec.rb`, `spec/components/molecules/instruction/user_rights/right_field_component_spec.rb`, `spec/organizers/instruction/update_user_rights_spec.rb`, `features/admin/gestion_des_droits/role_verificateur.feature` (create), `features/step_definitions/user_rights_steps.rb`

- [ ] **Step 1: Write the failing tests**

In `spec/models/rights/admin_authority_spec.rb`, replace the first example of `#allowed_role_types`:

```ruby
    it 'includes developer and verifier in addition to manager-level roles' do
      expect(authority.allowed_role_types).to eq(%w[reporter instructor manager developer verifier])
    end
```

In `spec/forms/instruction/user_right_form_spec.rb`, add inside the top-level `RSpec.describe`:

```ruby
  describe 'wallet registry rights' do
    subject(:form) { described_class.new(authority: Rights::AdminAuthority.new(create(:user, :admin)), email: 'user@gouv.fr', rights: [right]) }

    context 'with the verifier role on the registry' do
      let(:right) { valid_right(scope: 'dinum:registre_wallet', role_type: 'verifier') }

      it { is_expected.to be_valid }
    end

    [
      ['dinum:registre_wallet', 'instructor'],
      ['dinum:api_entreprise', 'verifier'],
      ['dinum:*', 'verifier'],
    ].each do |scope, role_type|
      context "with #{role_type} on #{scope}" do
        let(:right) { valid_right(scope:, role_type:) }

        it 'is rejected' do
          expect(form).not_to be_valid
          expect(form.errors.details[:rights]).to include(hash_including(error: :role_not_available_on_scope))
        end
      end
    end
  end
```

In the right field component spec, add:

```ruby
  it 'offers the verifier role and the registry to an admin' do
    admin = create(:user, :admin)

    render_inline(described_class.new(index: 0, scope: '', role_type: '', permissions: Rights::AdminAuthority.new(admin)))

    expect(page).to have_select('instruction_user_right_form[rights][][role_type]', with_options: ['Vérificateur'])
    expect(page).to have_select('instruction_user_right_form[rights][][scope]', with_options: ['Registre des parties utilisatrices du wallet'])
  end

  it 'offers neither to a manager of all DINUM services' do
    render_component(index: 0, actor: create(:user, roles: ['dinum:*:manager']))

    expect(page).to have_no_select('instruction_user_right_form[rights][][role_type]', with_options: ['Vérificateur'])
    expect(page).to have_no_select('instruction_user_right_form[rights][][scope]', with_options: ['Registre des parties utilisatrices du wallet'])
  end
```

In `spec/organizers/instruction/update_user_rights_spec.rb`, add inside the top-level `RSpec.describe`:

```ruby
  describe 'removing the wallet verifier role' do
    let(:admin) { create(:user, :admin) }
    let(:verifier) { create(:user, :wallet_verifier) }

    def remove_rights(authority:, actor:)
      described_class.call(authority:, actor:, user: verifier, new_roles: [])
    end

    it 'is done by an admin and tracked with its author and date' do
      remove_rights(authority: Rights::AdminAuthority.new(admin), actor: admin)

      expect(verifier.reload.verifier?).to be false
      expect(AdminEvent.last).to have_attributes(
        name: 'user_rights_changed_by_admin',
        admin:,
        entity: verifier,
        before_attributes: { 'roles' => ['dinum:registre_wallet:verifier'] },
        after_attributes: { 'roles' => [] },
        created_at: be_present
      )
    end

    it 'is out of reach of a manager of all DINUM services' do
      manager = create(:user, roles: ['dinum:*:manager'])

      remove_rights(authority: Rights::ManagerAuthority.new(manager), actor: manager)

      expect(verifier.reload.verifier?).to be true
    end
  end
```

Create `features/admin/gestion_des_droits/role_verificateur.feature`:

```gherkin
# language: fr

Fonctionnalité: Admin — Gestion des droits — rôle de vérificateur du registre wallet
  En tant qu’administrateur, je désigne les personnes qui vérifient les
  demandes d’enregistrement au registre wallet.

  Contexte:
    Sachant que je suis un administrateur
    Et que je me connecte

  Scénario: Je donne le rôle de vérificateur
    Quand il y a l'utilisateur "verif@gouv.fr" sans rôle
    Et que je me rends sur la page d'ajout de droits
    Et que je remplis "Email de l’utilisateur" avec "verif@gouv.fr"
    Et que je sélectionne "Registre des parties utilisatrices du wallet" pour "Portée des droits"
    Et que je sélectionne "Vérificateur" pour "Rôle"
    Et que je clique sur "Valider les modifications"
    Alors il y a un message de succès contenant "mis à jour"
    Et l'utilisateur "verif@gouv.fr" a les rôles "dinum:registre_wallet:verifier"
    Et le journal des actions admin trace un changement de droits par moi sur "verif@gouv.fr"
    Et le tableau des utilisateurs contient le badge "Vérificateur"

  Scénario: Je ne peux pas donner un rôle d’instruction sur le registre
    Quand il y a l'utilisateur "verif@gouv.fr" sans rôle
    Et que je me rends sur la page d'ajout de droits
    Et que je remplis "Email de l’utilisateur" avec "verif@gouv.fr"
    Et que je sélectionne "Registre des parties utilisatrices du wallet" pour "Portée des droits"
    Et que je sélectionne "Instructeur" pour "Rôle"
    Et que je clique sur "Valider les modifications"
    Alors la page contient "ce rôle n’est pas disponible sur cette portée"

  Scénario: Une adresse sans compte ne reçoit aucun rôle
    Quand je me rends sur la page d'ajout de droits
    Et que je remplis "Email de l’utilisateur" avec "inconnu@gouv.fr"
    Et que je sélectionne "Registre des parties utilisatrices du wallet" pour "Portée des droits"
    Et que je sélectionne "Vérificateur" pour "Rôle"
    Et que je clique sur "Valider les modifications"
    Alors la page contient le message d’adresse sans compte
    Et aucun compte n’existe pour "inconnu@gouv.fr"
```

Append to `features/step_definitions/user_rights_steps.rb`:

```ruby
Alors('le journal des actions admin trace un changement de droits par moi sur {string}') do |email|
  event = AdminEvent.where(name: 'user_rights_changed_by_admin', entity: User.find_by!(email:)).sole

  expect(event.admin).to eq(current_user!)
  expect(event.created_at).to be_present
end

Alors('la page contient le message d’adresse sans compte') do
  message = Instruction::UserRightForm.new(authority: nil).errors.generate_message(:email, :not_found)

  expect(page).to have_text(message)
end

Alors('aucun compte n’existe pour {string}') do |email|
  expect(User.find_by(email:)).to be_nil
end
```

- [ ] **Step 2: Run them and check they fail**

```bash
bundle exec rspec spec/models/rights/admin_authority_spec.rb spec/forms/instruction/user_right_form_spec.rb spec/components/molecules/instruction/user_rights/right_field_component_spec.rb spec/organizers/instruction/update_user_rights_spec.rb
bundle exec cucumber features/admin/gestion_des_droits/role_verificateur.feature
```

Expected: FAIL (no « Vérificateur » option).

- [ ] **Step 3: Allow the role for admins only**

`app/models/rights/admin_authority.rb`:

```ruby
  ALLOWED_ROLE_TYPES = %w[reporter instructor manager developer verifier].freeze
```

`Rights::ManagerAuthority` does not change.

- [ ] **Step 4: Validate the pair**

In `app/models/instruction/right_validator.rb`, replace the last line of `errors` and add two private methods:

```ruby
    [role_type_error, scope_error].compact.presence || [pair_error].compact
```

```ruby
  def pair_error
    return if rights.all? { |r| ParsedRole.valid?("#{r[:scope]}:#{r[:role_type]}") }

    %i[rights role_not_available_on_scope]
  end
```

In `config/locales/activerecord.fr.yml`, next to `role_type_not_allowed`:

```yaml
              role_not_available_on_scope: 'sont invalides : ce rôle n’est pas disponible sur cette portée. « Vérificateur » est le seul rôle du registre wallet, et il n’existe que sur ce registre'
```

- [ ] **Step 5: Label, help and badge**

In `config/locales/instruction.fr.yml`, under `user_rights.roles` add `verifier: Vérificateur`, and under `user_rights.new.roles_help` add:

```yaml
          verifier: Peut vérifier les demandes d’enregistrement au registre wallet. Ne donne aucun droit sur les habilitations.
```

In `app/components/atoms/color_badge_component.rb`, add to `ROLE_COLORS`:

```ruby
    'verifier' => 'green-emeraude',
```

In `_roles_help.html.erb`, replace the hardcoded list so only admins see the new role:

```erb
    <% @authority.allowed_role_types.each do |role_type| %>
```

- [ ] **Step 6: Run the tests, including non-regression (CA8)**

```bash
bundle exec rspec spec/models/rights/admin_authority_spec.rb spec/models/rights/manager_authority_spec.rb spec/forms/instruction/user_right_form_spec.rb spec/components/molecules/instruction/user_rights/right_field_component_spec.rb spec/components/molecules/instruction/user_rights/table_row_component_spec.rb spec/components/atoms/color_badge_component_spec.rb spec/organizers/instruction/update_user_rights_spec.rb spec/organizers/admin/update_user_roles_spec.rb
bundle exec cucumber features/admin/gestion_des_droits/role_verificateur.feature features/admin/gestion_des_droits/j_ajoute_des_droits.feature features/instructeurs/gestion_des_droits/j_ajoute_des_droits.feature features/instructeurs/gestion_des_droits/droits_fd_wildcard.feature
```

Expected: PASS.

- [ ] **Step 7: Lint and commit**

```bash
bundle exec rubocop app/models app/components spec/models spec/forms spec/components spec/organizers features/step_definitions
git add app/models app/components app/views/instruction/user_rights config/locales spec features
git commit -m 'Permet aux administrateurs d’attribuer le rôle de vérificateur' -m 'Sans moyen de désigner des vérificateurs, personne ne peut vérifier les demandes au registre. L’attribution passe par l’écran « Gestion des droits », déjà tracé et réservé aux comptes existants. Les managers en sont exclus : seul un administrateur choisit qui vérifie.'
```

---

### Task 4: Protected registry page

**Files:**
- Create: `app/policies/verification/wallet_registry_policy.rb`, `app/controllers/verification/wallet_registry_controller.rb`, `app/views/verification/wallet_registry/show.html.erb`, `config/locales/verification.fr.yml`, `spec/policies/verification/wallet_registry_policy_spec.rb`, `features/verification_registre_wallet.feature`, `features/step_definitions/verification_steps.rb`
- Modify: `config/routes.rb`, `app/views/layouts/header/_tools.html.erb`, `config/locales/fr.yml`, `config/locales/page_titles.fr.yml`

- [ ] **Step 1: Write the failing tests**

`spec/policies/verification/wallet_registry_policy_spec.rb`:

```ruby
require 'rails_helper'

RSpec.describe Verification::WalletRegistryPolicy do
  subject(:policy) { described_class.new(UserContext.new(user, 'localhost'), %i[verification wallet_registry]) }

  context 'with the verifier role' do
    let(:user) { create(:user, :wallet_verifier) }

    it { expect(policy.show?).to be true }
  end

  [[], %w[admin], %w[dinum:*:instructor], %w[dinum:*:manager], %w[dinum:registre_wallet:instructor]].each do |roles|
    context "with roles #{roles}" do
      let(:user) { create(:user, roles:) }

      it { expect(policy.show?).to be false }
    end
  end
end
```

`features/verification_registre_wallet.feature`:

```gherkin
# language: fr

Fonctionnalité: Accès à la vérification du registre wallet
  Seules les personnes désignées vérifient les demandes d’enregistrement.

  Scénario: Un vérificateur ouvre la page du registre depuis le menu
    Sachant que je suis un vérificateur du registre wallet
    Et que je me connecte
    Alors la page ne contient pas de lien "Espace instruction"
    Quand je clique sur "Vérification"
    Alors le titre principal de la page contient "Demandes d’enregistrement"

  Scénario: Le retrait du rôle prend effet tout de suite
    Sachant que je suis un vérificateur du registre wallet
    Et que je me connecte
    Quand mon rôle de vérificateur est retiré
    Et que je me rends sur le chemin "/verification/registre-wallet"
    Alors je suis sur la page "Demandes et habilitations"
    Et il y a un message d'erreur contenant "Vous n'avez pas le droit d'accéder à cette page"
    Et la page ne contient pas de lien "Vérification"

  Scénario: Un manager de tous les services DINUM n’a pas accès
    Sachant que je suis un manager de tout "dinum"
    Et que je me connecte
    Quand je me rends sur le chemin "/verification/registre-wallet"
    Alors je suis sur la page "Demandes et habilitations"
    Et il y a un message d'erreur contenant "Vous n'avez pas le droit d'accéder à cette page"
    Et la page ne contient pas de lien "Vérification"
```

`features/step_definitions/verification_steps.rb`:

```ruby
Sachantque('je suis un vérificateur du registre wallet') do
  user = FactoryBot.create(:user, :wallet_verifier, email: 'verificateur@gouv.fr')

  @current_user_email = user.email
  mock_identity_federators(user)
end

Quand('mon rôle de vérificateur est retiré') do
  current_user!.update!(roles: [])
end
```

- [ ] **Step 2: Run them and check they fail**

```bash
bundle exec rspec spec/policies/verification/wallet_registry_policy_spec.rb
bundle exec cucumber features/verification_registre_wallet.feature
```

Expected: FAIL (`uninitialized constant Verification`).

- [ ] **Step 3: Implement**

`config/routes.rb`, above `namespace :instruction do`:

```ruby
  namespace :verification do
    get 'registre-wallet', to: 'wallet_registry#show', as: :wallet_registry
  end
```

`app/policies/verification/wallet_registry_policy.rb`:

```ruby
class Verification::WalletRegistryPolicy < ApplicationPolicy
  def show?
    user.verifier?
  end
end
```

`app/controllers/verification/wallet_registry_controller.rb`:

```ruby
class Verification::WalletRegistryController < AuthenticatedUserController
  def show
    authorize %i[verification wallet_registry]
  end
end
```

`app/views/verification/wallet_registry/show.html.erb`:

```erb
<% set_title! t('page_titles.verification_wallet_registry') %>

<h1 class="fr-h2 fr-my-5w"><%= t('.title') %></h1>
```

`config/locales/verification.fr.yml`:

```yaml
fr:
  verification:
    wallet_registry:
      show:
        title: Demandes d’enregistrement
```

`config/locales/page_titles.fr.yml`, next to `instruction_user_rights`:

```yaml
    verification_wallet_registry: Demandes d’enregistrement
```

`config/locales/fr.yml`, under `layouts.header.tools.links`:

```yaml
          verification:
            title: Vérification
```

`app/views/layouts/header/_tools.html.erb`, after the `reporter?` block:

```erb
      <% if current_user.verifier? %>
        <li>
          <a class="fr-link fr-icon-checkbox-circle-fill" href="<%= verification_wallet_registry_path %>">
            <%= t('.links.verification.title') %>
          </a>
        </li>
      <% end %>
```

- [ ] **Step 4: Run the tests**

```bash
bundle exec rspec spec/policies/verification/wallet_registry_policy_spec.rb
bundle exec cucumber features/verification_registre_wallet.feature features/acces_espaces_en_fonction_des_roles.feature
```

Expected: PASS.

- [ ] **Step 5: Lint and commit**

```bash
bundle exec rubocop app/policies/verification app/controllers/verification config/routes.rb spec/policies/verification features/step_definitions/verification_steps.rb
git add app/policies/verification app/controllers/verification app/views/verification app/views/layouts/header/_tools.html.erb config/routes.rb config/locales spec/policies/verification features/verification_registre_wallet.feature features/step_definitions/verification_steps.rb
git commit -m 'Réserve la page du registre aux vérificateurs' -m 'Les écrans de vérification à venir ont besoin d’une adresse protégée, et le rôle doit pouvoir être recetté avant eux : son attribution comme son retrait se constatent ainsi dans l’application. La liste des demandes viendra s’y ajouter.'
```

---

### Task 5: Seeds

**Files:**
- Modify: `app/lib/seeds/test_accounts.rb`
- Test: `spec/lib/seeds_spec.rb`

- [ ] **Step 1: Write the failing expectations**

In `spec/lib/seeds_spec.rb`, add to `expected_roles_by_email`:

```ruby
          'verificateur-wallet@yopmail.com' => %w[dinum:registre_wallet:verifier],
```

and add after the `admin-instructeur` example:

```ruby
      it 'gives admin-instructeur no role on the wallet registry' do
        expect(User.find_by!(email: 'admin-instructeur@yopmail.com').roles.grep(/registre_wallet/)).to be_empty
      end
```

- [ ] **Step 2: Run it and check it fails**

Run: `bundle exec rspec spec/lib/seeds_spec.rb`
Expected: FAIL.

- [ ] **Step 3: Implement**

In `ACCOUNTS`, after `interne-sans-droit@yopmail.com`:

```ruby
    'verificateur-wallet@yopmail.com' => { organization: :dinum, roles: %w[dinum:registre_wallet:verifier] },
```

In `PROFILES`:

```ruby
    'verificateur-wallet@yopmail.com' => { given_name: 'Dominique', family_name: 'Vérificateur wallet', job_title: 'Vérification du registre wallet', phone_number: '0199000126' },
```

Replace the guard in `all_manager_roles`:

```ruby
      next unless definition.provider_slug && definition.accepts_role_type?(:manager)
```

- [ ] **Step 4: Run the spec, lint and commit**

```bash
bundle exec rspec spec/lib/seeds_spec.rb
bundle exec rubocop app/lib/seeds spec/lib/seeds_spec.rb
git add app/lib/seeds/test_accounts.rb spec/lib/seeds_spec.rb
git commit -m 'Ajoute un compte de recette pour la vérification du registre' -m 'La recette a besoin d’un compte qui n’a que le rôle de vérificateur pour constater ce qu’il voit. Le compte admin-instructeur ne doit plus recevoir un rôle de manager que le registre refuse.'
```

---

### Task 6: Final checks

- [ ] Run `bundle exec rubocop` and expect no offense.
- [ ] Run `grep -rn "User::ROLES\|dinum:\*" app` and check that no caller assumes every definition accepts every role. `Admin::RemoveHabilitationTypeRoles` only handles database types, which keep the default roles.
- [ ] Run the `accessibility:audit` skill on `app/views/instruction/user_rights/new.html.erb`, `app/views/verification/wallet_registry/show.html.erb` and `app/views/layouts/header/_tools.html.erb` (CA7). Fix what concerns this change.
- [ ] Check both screens in the browser with `admin-instructeur@yopmail.com` and `verificateur-wallet@yopmail.com`, including keyboard navigation.
- [ ] Check `git diff --stat origin/feature/dpp-206-us-se-connecter-avec-proconnect-et-demarrer...HEAD` lists no file under `docs/superpowers/`.
- [ ] Draft, without posting: the PR description following `.github/PULL_REQUEST_TEMPLATE.md`, and the Linear test protocol for the PO, including the gaps listed in the spec.
