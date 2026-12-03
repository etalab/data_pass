require 'rails_helper'
require Rails.root.join('db/migrate/20261203100000_remove_fondations_mi_siaf_scopes_from_subventions_associations.rb')

RSpec.describe RemoveFondationsMiSiafScopesFromSubventionsAssociations do
  let(:fondations_scopes) { %w[fondations_mi_siaf fondations_mi_siaf_comptes] }
  let(:other_scopes) { %w[associations_djepva unites_legales_etablissements_insee] }

  def migrate(direction)
    ActiveRecord::Migration.suppress_messages { described_class.new.migrate(direction) }
  end

  def scopes_of(record)
    JSON.parse(record.reload.data['scopes'])
  end

  def request_from(form_uid, *traits)
    create(:authorization_request, form_uid.tr('-', '_').to_sym, *traits, scopes: other_scopes + fondations_scopes)
  end

  def authorization_from(form_uid)
    authorization = create(:authorization, authorization_request_trait: form_uid.tr('-', '_').to_sym)
    authorization.update_columns(form_uid:, data: authorization.data.merge('scopes' => (other_scopes + fondations_scopes).to_json))
    authorization
  end

  describe 'up' do
    %i[draft submitted].each do |state|
      it "removes the foundations scopes from a #{state} request of the subventions des associations form and keeps its other scopes" do
        request = request_from('api-entreprise-subventions-associations', state)

        migrate(:up)

        expect(scopes_of(request)).to match_array(other_scopes)
      end
    end

    it 'removes the foundations scopes from an authorization of the subventions des associations form and keeps its other scopes' do
      authorization = authorization_from('api-entreprise-subventions-associations')

      migrate(:up)

      expect(scopes_of(authorization)).to match_array(other_scopes)
    end

    %w[
      api-entreprise-socle-de-base
      api-entreprise-marches-publics
      api-entreprise-aides-publiques
      api-entreprise-detection-fraude
      api-entreprise
    ].each do |form_uid|
      it "leaves a request made with the #{form_uid} form untouched" do
        request = request_from(form_uid, :submitted)

        migrate(:up)

        expect(scopes_of(request)).to match_array(other_scopes + fondations_scopes)
      end

      it "leaves an authorization of the #{form_uid} form untouched" do
        authorization = authorization_from(form_uid)

        migrate(:up)

        expect(scopes_of(authorization)).to match_array(other_scopes + fondations_scopes)
      end
    end

    it 'does not attribute the removal of the foundations scopes to the applicant on their next submission' do
      request = request_from('api-entreprise-subventions-associations', :submitted)
      CreateAuthorizationRequestChangelog.call(authorization_request: request)

      migrate(:up)
      changelog = CreateAuthorizationRequestChangelog.call(authorization_request: request.reload).changelog

      expect(changelog.diff).not_to have_key('scopes')
    end
  end

  describe 'down' do
    it 'does not give the foundations scopes back to the subventions des associations form' do
      request = request_from('api-entreprise-subventions-associations', :submitted)
      migrate(:up)

      migrate(:down)

      expect(scopes_of(request)).to match_array(other_scopes)
    end
  end
end
