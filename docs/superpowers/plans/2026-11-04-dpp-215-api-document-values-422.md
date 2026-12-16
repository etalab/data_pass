# API : rejeter les valeurs non-fichier sur les clés de documents (DPP-215) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** `POST /api/v1/demandes` and `PATCH /api/v1/demandes/:id` answer a 422 (instead of a 500) when a document key receives something that is not an uploaded file.

**Architecture:** A new interactor `ValidateAPIDocumentValues`, placed right after `ValidateAPIDataKeys` in `CreateAuthorizationRequestFromAPI` and `UpdateAuthorizationRequestFromAPI`. It fails with a new `invalid_document_values` error rendered by the existing `:data_keys` format of `APIErrorsFacade` (one JSON:API error per key, pointer `/data/<key>`). Blank values (`nil`, `""`, `[]`, `[""]`) are let through.

**Tech Stack:** Rails, interactors/organizers, RSpec (interactor + request specs), ActiveStorage.

**Git rules for this repo:** no `Co-Authored-By`, no Claude session URL, commit messages explain WHY. Never `git add` anything under `docs/superpowers/` (this plan stays untracked). Branch: `feature/dpp-215-api-une-chaine-dans-un-champ-document-renvoie-une-500-au`.

---

## File Structure

- Create: `app/interactors/validate_api_document_values.rb` — rejects non-file, non-blank values on document keys.
- Create: `spec/interactors/validate_api_document_values_spec.rb`
- Modify: `config/locales/api_errors.fr.yml` — new `invalid_document_values` entry.
- Modify: `app/organizers/create_authorization_request_from_api.rb`, `app/organizers/update_authorization_request_from_api.rb` — wire the interactor.
- Modify: `spec/requests/api/v1/authorization_requests_write_spec.rb` — POST and PATCH cases.
- Modify: `docs/developers/tutorials/ecriture.md` — document the error and the multipart requirement.

---

### Task 1: Interactor and error message

**Files:**
- Create: `app/interactors/validate_api_document_values.rb`
- Create: `spec/interactors/validate_api_document_values_spec.rb`
- Modify: `config/locales/api_errors.fr.yml` (after the `invalid_data_keys` block, line ~39)

- [ ] **Step 1: Write the failing interactor spec**

```ruby
RSpec.describe ValidateAPIDocumentValues do
  describe '#call' do
    subject(:result) do
      described_class.call(
        authorization_request_params: ActionController::Parameters.new(params),
        authorization_request_form: authorization_request_form
      )
    end

    let(:authorization_request_form) { AuthorizationRequestForm.find('api-entreprise') }
    let(:pdf) { Rack::Test::UploadedFile.new('spec/fixtures/dummy.pdf', 'application/pdf') }

    context 'without any document key' do
      let(:params) { { 'intitule' => 'Mon projet' } }

      it { is_expected.to be_a_success }
    end

    context 'with uploaded files on a multiple document key' do
      let(:params) { { 'maquette_projet' => [pdf, pdf] } }

      it { is_expected.to be_a_success }
    end

    context 'with blank values' do
      [nil, '', [], [''], [nil]].each do |blank_value|
        context "with #{blank_value.inspect}" do
          let(:params) { { 'maquette_projet' => blank_value } }

          it { is_expected.to be_a_success }
        end
      end
    end

    context 'with a string' do
      let(:params) { { 'maquette_projet' => 'JVBERi0xLjQK' } }

      it { is_expected.to be_a_failure }

      it 'fails with invalid_document_values and exposes the key' do
        expect(result.error).to include(
          key: :invalid_document_values,
          errors: ['maquette_projet'],
          format: :data_keys
        )
      end
    end

    context 'with an array of strings' do
      let(:params) { { 'maquette_projet' => ['JVBERi0xLjQK'] } }

      it { is_expected.to be_a_failure }
    end

    context 'with a file mixed with a string' do
      let(:params) { { 'maquette_projet' => [pdf, 'JVBERi0xLjQK'] } }

      it { is_expected.to be_a_failure }
    end

    context 'with a hash' do
      let(:params) { { 'maquette_projet' => { 'io' => 'x' } } }

      it { is_expected.to be_a_failure }
    end

    context 'with several offending document keys' do
      let(:params) do
        { 'maquette_projet' => 'abc', 'document_complementaire' => ['def'], 'intitule' => 'ok' }
      end

      it 'lists each offending key once' do
        expect(result.error[:errors]).to contain_exactly('maquette_projet', 'document_complementaire')
      end
    end
  end
end
```

Before running, confirm the document names of `AuthorizationRequest::APIEntreprise` (`grep -n add_documents app/models/authorization_request/api_entreprise.rb`). If `document_complementaire` does not exist there, replace it in the last context with another real document name of that class.

- [ ] **Step 2: Run the spec to verify it fails**

Run: `make tests spec/interactors/validate_api_document_values_spec.rb` (without Docker: `bundle exec rspec spec/interactors/validate_api_document_values_spec.rb`)
Expected: FAIL with `uninitialized constant ValidateAPIDocumentValues`.

- [ ] **Step 3: Write the interactor**

`app/interactors/validate_api_document_values.rb`:

```ruby
class ValidateAPIDocumentValues < ApplicationInteractor
  include AuthorizationRequestPermittedKeys

  def call
    return if invalid_keys.empty?

    fail_with_error(:invalid_document_values, errors: invalid_keys, format: :data_keys)
  end

  private

  def invalid_keys
    @invalid_keys ||= document_names.select { |name| contains_non_file?(name) }
  end

  def document_names
    authorization_request_class.documents.map { |document| document.name.to_s }
  end

  def contains_non_file?(name)
    Array(context.authorization_request_params[name])
      .reject { |value| uploaded_file?(value) }
      .compact_blank
      .any?
  end

  def uploaded_file?(value)
    value.respond_to?(:original_filename)
  end
end
```

`respond_to?(:original_filename)` is deliberate: it accepts both `ActionDispatch::Http::UploadedFile` (real multipart requests) and `Rack::Test::UploadedFile` (specs), and no string, hash or array responds to it.

- [ ] **Step 4: Add the error message**

In `config/locales/api_errors.fr.yml`, right after the `invalid_data_keys` block:

```yaml
    invalid_document_values:
      title: Document invalide
      detail: "La clé « %{key} » doit contenir des fichiers envoyés en `multipart/form-data`, et non du texte (base64, URL…)."
```

- [ ] **Step 5: Run the spec to verify it passes**

Run: `make tests spec/interactors/validate_api_document_values_spec.rb`
Expected: all examples PASS.

- [ ] **Step 6: Commit**

```bash
git add app/interactors/validate_api_document_values.rb spec/interactors/validate_api_document_values_spec.rb config/locales/api_errors.fr.yml
git commit -m "Détecte les valeurs non-fichier sur les clés de documents de l’API

ActiveStorage interprète une chaîne reçue sur une clé de document comme
le signed_id d’un blob existant : la vérification de signature lève et
l’API répond 500. Le nouvel interactor identifie ces clés pour que
l’API puisse répondre 422 en pointant la clé fautive (DPP-215)."
```

---

### Task 2: Wire into both organizers, request specs

**Files:**
- Modify: `app/organizers/create_authorization_request_from_api.rb`
- Modify: `app/organizers/update_authorization_request_from_api.rb`
- Test: `spec/requests/api/v1/authorization_requests_write_spec.rb`

- [ ] **Step 1: Write the failing request specs**

In the `POST /api/v1/demandes` describe, after the `'with invalid data keys'` context (ends before `'with data that fails model validation'`, ~line 231):

```ruby
    context 'with a string on a document key' do
      let(:params) do
        {
          demande: {
            form_uid: 'api-entreprise',
            applicant: { email: 'user@example.com', given_name: 'A', family_name: 'B' },
            organization: { siret: '13002526500013' },
            data: { maquette_projet: ['JVBERi0xLjQK'] }
          }
        }
      end

      it 'returns 422 pointing at the document key' do
        create_request

        expect(response).to have_http_status(:unprocessable_content)
        expect(response.parsed_body['errors'].first).to include(
          'title' => 'Document invalide',
          'source' => { 'pointer' => '/data/maquette_projet' }
        )
      end

      it 'creates nothing' do
        write_token
        request_count = AuthorizationRequest.count

        create_request

        expect(AuthorizationRequest.count).to eq(request_count)
      end
    end
```

Check how `create_request` sends `params` at the top of the POST describe (lines 16-20); if it sends JSON via `as: :json`, keep it so, because the bug is reproduced with JSON. If it is form-encoded, add `as: :json` for these two examples only.

In the `PATCH` describe, after `'with invalid data keys'` (~line 486):

```ruby
    context 'with a string on a document key' do
      let(:params) do
        { demande: { data: { maquette_projet: ['JVBERi0xLjQK'] } } }
      end

      it 'returns 422 pointing at the document key' do
        update_request

        expect(response).to have_http_status(:unprocessable_content)
        expect(response.parsed_body['errors'].first).to include(
          'title' => 'Document invalide',
          'source' => { 'pointer' => '/data/maquette_projet' }
        )
      end
    end

    context 'with an uploaded file on a document key' do
      let(:params) do
        {
          demande: {
            data: {
              maquette_projet: [Rack::Test::UploadedFile.new('spec/fixtures/dummy.pdf', 'application/pdf')]
            }
          }
        }
      end

      it 'still accepts the file' do
        update_request

        expect(response).to have_http_status(:ok)
      end
    end
```

For the PATCH string case the request must be JSON (`patch ..., params:, headers:, as: :json` in a local override) or the string reproduces the bug only in JSON: use `subject(:update_request) { patch "/api/v1/demandes/#{authorization_request.id}", params:, headers: auth_headers, as: :json }` inside the first new context, and keep the default `subject` for the multipart context.

- [ ] **Step 2: Run to verify the string cases fail with a 500**

Run: `make tests spec/requests/api/v1/authorization_requests_write_spec.rb -e 'string on a document key'`
Expected: FAIL (`ActiveSupport::MessageVerifier::InvalidSignature` raised, or status 500). The uploaded-file case should already PASS (regression guard).

- [ ] **Step 3: Wire the interactor**

`app/organizers/create_authorization_request_from_api.rb`:

```ruby
  organize ResolveAuthorizationRequestForm,
    ValidateAPIDataKeys,
    ValidateAPIDocumentValues,
    ValidateAPIMetadata,
```

`app/organizers/update_authorization_request_from_api.rb`:

```ruby
  organize EnsureAuthorizationRequestIsUpdatable,
    ValidateAPIDataKeys,
    ValidateAPIDocumentValues,
    ValidateAPIMetadata,
```

- [ ] **Step 4: Run to verify everything passes**

Run: `make tests spec/requests/api/v1/authorization_requests_write_spec.rb spec/interactors/validate_api_document_values_spec.rb spec/facades/api_errors_facade_spec.rb`
Expected: all PASS.

- [ ] **Step 5: Commit**

```bash
git add app/organizers/create_authorization_request_from_api.rb app/organizers/update_authorization_request_from_api.rb spec/requests/api/v1/authorization_requests_write_spec.rb
git commit -m "Répond 422 plutôt que 500 quand l’API reçoit du texte sur un champ document

Un intégrateur qui envoie un fichier en base64 ou en URL en JSON obtenait
une 500 sans indication. La validation s’exécute juste après celle des
clés, avant l’affectation à la demande, sur la création et la mise à jour
(DPP-215)."
```

---

### Task 3: Documentation

**Files:**
- Modify: `docs/developers/tutorials/ecriture.md` (Étape 3 ~line 62; `#### Erreurs 422` table ~line 273)
- Check: `app/views/developers/tutorials/show.html.erb`, `config/openapi/`

- [ ] **Step 1: Check how tutorials are rendered and whether OpenAPI mentions documents**

Run: `grep -n "ecriture\|\.md" app/views/developers/tutorials/show.html.erb app/controllers/developers/tutorials_controller.rb; grep -rn -i "maquette\|document\|multipart" config/openapi | head`
Expected: the view renders the markdown file (no duplicate copy to edit). If OpenAPI describes document fields, add the same multipart note there; otherwise skip.

- [ ] **Step 2: Document the rule in "Étape 3"**

After the sentence `Seules les clés listées dans definition.data seront acceptées…` add:

```markdown
Les clés de documents (par exemple `maquette_projet`) n’acceptent que des fichiers envoyés en `multipart/form-data`. Un texte (contenu base64, URL…) est refusé avec une erreur `422` « Document invalide », dont `source.pointer` désigne la clé en cause. Une valeur vide (`null`, `""`, `[]`) est ignorée.
```

- [ ] **Step 3: Add the row to the `Erreurs 422` table (PATCH section)**

```markdown
| « Document invalide » | une clé de document ne reçoit pas un fichier `multipart/form-data` | `/data/<champ>` |
```

Also add a line to the `POST` 422 list near line 159-164 if it enumerates causes in the same style: « une clé de document reçoit du texte au lieu d’un fichier : erreur « Document invalide » ; ».

- [ ] **Step 4: Commit**

```bash
git add docs/developers/tutorials/ecriture.md
git commit -m "Documente le refus des valeurs non-fichier sur les champs document de l’API

Les intégrateurs doivent savoir que les fichiers ne passent qu’en
multipart/form-data, et comment lire l’erreur 422 correspondante (DPP-215)."
```

---

### Task 4: Final checks

- [ ] **Step 1: Lint** — Run: `make fix-lint` (without Docker: `bundle exec rubocop -A`). Expected: no offenses; re-stage and amend into the relevant commit if it changed anything (`git status` first).
- [ ] **Step 2: Wider regression** — Run: `make tests spec/requests/api spec/organizers spec/interactors spec/facades`. Expected: all PASS.
- [ ] **Step 3: Confirm the diff** — Run: `git diff develop --stat`. Expected: no file under `docs/superpowers/`.
- [ ] **Step 4: Stop.** Do not push, open the PR or touch Linear: those need the user's go-ahead (PR template, two test protocols, sandbox rules in CLAUDE.md).
