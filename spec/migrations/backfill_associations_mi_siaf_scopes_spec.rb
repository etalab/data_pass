require 'rails_helper'
require Rails.root.join('db/migrate/20261211100000_backfill_associations_mi_siaf_scopes.rb')

RSpec.describe BackfillAssociationsMiSiafScopes do
  let(:socle_scope) { 'associations_mi_siaf' }
  let(:comptes_scope) { 'associations_mi_siaf_comptes' }
  let(:existing_scopes) { %w[associations_djepva unites_legales_etablissements_insee] }

  def migrate(direction)
    ActiveRecord::Migration.suppress_messages { described_class.new.migrate(direction) }
  end

  def scopes_of(record)
    JSON.parse(record.reload.data['scopes'])
  end

  def request_from(form_uid, *traits, scopes: existing_scopes)
    create(:authorization_request, form_uid.tr('-', '_').to_sym, *traits, scopes:)
  end

  def authorization_from(form_uid)
    authorization = create(:authorization, authorization_request_trait: form_uid.tr('-', '_').to_sym)
    authorization.update_columns(form_uid:, data: authorization.data.merge('scopes' => existing_scopes.to_json))
    authorization
  end

  describe 'up' do
    it 'adds the associations base data and accounts, and nothing else, to a subventions des associations request' do
      request = request_from('api-entreprise-subventions-associations', :submitted)

      migrate(:up)

      expect(scopes_of(request)).to contain_exactly(*existing_scopes, socle_scope, comptes_scope)
    end

    it 'adds the associations base data and accounts, and nothing else, to a subventions des associations authorization' do
      authorization = authorization_from('api-entreprise-subventions-associations')

      migrate(:up)

      expect(scopes_of(authorization)).to contain_exactly(*existing_scopes, socle_scope, comptes_scope)
    end

    %w[
      api-entreprise
      api-entreprise-socle-de-base
      api-entreprise-marches-publics
      api-entreprise-aides-publiques
      api-entreprise-detection-fraude
      api-entreprise-editeur
      api-entreprise-mgdis
      api-entreprise-portail-gru-instruction
    ].each do |form_uid|
      it "leaves a request made with the #{form_uid} form untouched" do
        request = request_from(form_uid, :submitted)

        migrate(:up)

        expect(scopes_of(request)).to match_array(existing_scopes)
      end

      it "leaves an authorization of the #{form_uid} form untouched" do
        authorization = authorization_from(form_uid)

        migrate(:up)

        expect(scopes_of(authorization)).to match_array(existing_scopes)
      end
    end

    it 'does not duplicate a scope a subventions des associations request already holds' do
      request = request_from('api-entreprise-subventions-associations', :draft, scopes: existing_scopes + [socle_scope])

      migrate(:up)

      expect(scopes_of(request).tally.values_at(socle_scope, comptes_scope)).to eq([1, 1])
    end

    it 'does not attribute the associations scopes to the applicant on their next submission' do
      request = request_from('api-entreprise-subventions-associations', :submitted)

      migrate(:up)
      changelog = CreateAuthorizationRequestChangelog.call(authorization_request: request.reload).changelog

      expect(changelog.diff).not_to have_key('scopes')
    end
  end

  describe 'down' do
    it 'removes the associations base data and accounts and keeps the other scopes' do
      request = request_from('api-entreprise-subventions-associations', :submitted)
      migrate(:up)

      migrate(:down)

      expect(scopes_of(request)).to match_array(existing_scopes)
    end
  end
end
