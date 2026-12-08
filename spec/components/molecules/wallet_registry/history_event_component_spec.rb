require 'rails_helper'

RSpec.describe Molecules::WalletRegistry::HistoryEventComponent, type: :component do
  subject(:rendered) { render_inline(described_class.new(authorization_request_event: event)) }

  let(:authorization_request) { create(:authorization_request, :registre_wallet, state: 'submitted') }
  let(:author) { create(:user, given_name: 'Camille', family_name: 'Martin') }
  let(:event) do
    create(:authorization_request_event, :approve, authorization_request:, user: author, created_at: Time.zone.parse('2026-10-15 16:45'))
  end

  it 'shows the author of the event' do
    expect(rendered.text).to include('MARTIN Camille')
  end

  it 'shows both the date and the time of the event' do
    expect(rendered.text).to include('15/10/2026 à 16:45')
  end

  it 'does not link to the authorization, which a verifier may not open' do
    expect(rendered.css('a')).to be_empty
  end

  it 'says that the verifier registered the organization' do
    expect(rendered.text.squish).to include('MARTIN Camille a inscrit l’organisation au registre.')
  end

  context 'with a point checked by the verifier' do
    let(:event) do
      create(:authorization_request_event, :wallet_identity_check, authorization_request:, user: author, point: 'website', result: 'conforming')
    end

    it 'says which point the verifier classified, and how' do
      expect(rendered.text.squish).to include('MARTIN Camille a classé le point « Site internet » conforme.')
    end

    it 'has no details to expand' do
      expect(rendered.css('button')).to be_empty
    end
  end

  context 'with a point classified non conforming' do
    let(:event) do
      create(:authorization_request_event, :wallet_identity_check, authorization_request:, user: author, point: 'service_name', result: 'non_conforming', reason: 'La pièce ne porte pas ce nom.')
    end

    it 'gives its reason' do
      expect(rendered.text.squish).to include('MARTIN Camille a classé le point « Nom du service » non conforme.')
      expect(rendered.text).to include('La pièce ne porte pas ce nom.')
    end
  end
end
