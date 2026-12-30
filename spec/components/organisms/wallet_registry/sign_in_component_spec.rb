require 'rails_helper'

RSpec.describe Organisms::WalletRegistry::SignInComponent, type: :component do
  subject(:rendered) do
    render_inline(described_class.new(answer:, violation:, verification:, eligibility:, signed_in:))
  end

  let(:answer) { nil }
  let(:violation) { nil }
  let(:verification) { nil }
  let(:signed_in) { false }
  let(:organization) { nil }
  let(:certified_organization) { nil }
  let(:eligibility) { organization && instance_double(WalletRegistry::Eligibility, organization:, certified_organization:) }
  let(:executive_journey_open) { true }

  before do
    allow(FeatureFlag).to receive(:enabled?).and_call_original
    allow(FeatureFlag).to receive(:enabled?).with(:proconnect_dirigeant).and_return(executive_journey_open)
  end

  def pro_connect_form
    rendered.at_css('form')
  end

  def hidden_field(name)
    pro_connect_form.at_css("input[type=hidden][name=#{name}]")&.[]('value')
  end

  context 'when a signed out visitor answered agent' do
    let(:answer) { 'agent' }

    it 'gives the usual ProConnect button, back to the registry with the answer' do
      expect(pro_connect_form['action']).to eq('/auth/proconnect')
      expect(hidden_field('return_to')).to eq('/demandes/registre_wallet/nouveau?eligibility_confirmed=true&parcours=agent')
      expect(hidden_field('parcours')).to be_nil
    end

    it 'recalls the answer and refuses nothing before the sign in' do
      expect(rendered).to have_css('#wallet_registry_answer', text: 'un agent d’une administration ou d’une collectivité')
      expect(rendered).to have_no_css('#wallet_registry_refusal')
    end

    it 'announces the identity check only once, in the answer' do
      expect(rendered).to have_css('#wallet_registry_answer', text: 'FranceConnect')
      expect(rendered).to have_no_css('#identity_check_notice')
    end
  end

  context 'when a signed out visitor gives an answer that the tree does not offer' do
    let(:answer) { 'admin' }

    it 'forgets the answer' do
      expect(rendered).to have_no_css('#wallet_registry_answer')
      expect(hidden_field('return_to')).to eq('/demandes/registre_wallet/nouveau?eligibility_confirmed=true')
    end
  end

  context 'when a signed out visitor answered dirigeant' do
    let(:answer) { 'dirigeant' }

    it 'opens the executive journey from the usual ProConnect button' do
      expect(pro_connect_form['action']).to eq('/auth/proconnect')
      expect(hidden_field('parcours')).to eq('dirigeant')
      expect(rendered).to have_css('#wallet_registry_answer', text: 'ProConnect vous demandera de vous identifier avec FranceConnect')
    end

    context 'when the executive journey is closed' do
      let(:executive_journey_open) { false }

      it 'gives the usual button and does not promise the certification' do
        expect(hidden_field('parcours')).to be_nil
        expect(rendered).to have_css('#wallet_registry_answer', exact_text: 'Vous avez répondu : le dirigeant d’une entreprise. ProConnect peut vous demander de vérifier votre identité avec FranceConnect.')
      end
    end
  end

  context 'when a signed in member of a company without certification has no answer' do
    let(:signed_in) { true }
    let(:violation) { :executive_certification_required }
    let(:organization) { build(:organization, siret: '32816124500027') }

    it 'offers the executive certification of the organization of the connection' do
      expect(pro_connect_form['action']).to eq('/auth/proconnect_dirigeant')
      expect(hidden_field('siret_hint')).to eq('32816124500027')
    end

    it 'explains that the certification is required' do
      expect(rendered).to have_css('#wallet_registry_refusal', text: 'seul son dirigeant peut l’enregistrer')
    end

    it 'keeps the signed in user on the registry when changing the answer' do
      expect(rendered).to have_link('Changer de réponse', href: '/demandes/registre_wallet/nouveau?changer_de_reponse=true')
    end

    context 'when the executive journey is closed' do
      let(:executive_journey_open) { false }

      it 'gives the usual button and says the certification is unavailable' do
        expect(pro_connect_form['action']).to eq('/auth/proconnect')
        expect(rendered).to have_css('#wallet_registry_refusal', text: 'les entreprises ne peuvent pas encore s’enregistrer en ligne')
      end
    end
  end

  context 'when a signed in member of a company without certification answered dirigeant' do
    let(:signed_in) { true }
    let(:answer) { 'dirigeant' }
    let(:violation) { :executive_certification_required }
    let(:organization) { build(:organization, siret: '32816124500027') }

    it 'says that ProConnect has not confirmed the executive yet, and how to go on' do
      expect(rendered).to have_css('#wallet_registry_refusal h3', exact_text: "ProConnect n’a pas confirmé que vous dirigez #{organization.name}")
      expect(rendered).to have_css('#wallet_registry_refusal', text: 'Identifiez-vous avec ProConnect pour le confirmer')
      expect(rendered).to have_css('#wallet_registry_refusal', text: 'registre.portefeuille@data.gouv.fr')
    end

    it 'informs rather than refuses, since a step remains' do
      expect(rendered).to have_css('#wallet_registry_refusal.fr-alert--info')
      expect(rendered).to have_no_css('.fr-alert--error')
    end

    it 'keeps the executive certification button and the link to change the answer' do
      expect(pro_connect_form['action']).to eq('/auth/proconnect_dirigeant')
      expect(rendered).to have_link('Changer de réponse')
    end

    context 'when the executive journey is closed' do
      let(:executive_journey_open) { false }

      it 'still says the certification is unavailable' do
        expect(rendered).to have_css('#wallet_registry_refusal', text: 'les entreprises ne peuvent pas encore s’enregistrer en ligne')
      end
    end
  end

  context 'when a signed in member of a company without certification answered agent' do
    let(:signed_in) { true }
    let(:answer) { 'agent' }
    let(:violation) { :executive_certification_required }
    let(:organization) { build(:organization, siret: '32816124500027') }

    it 'explains that only the executive can register the company' do
      expect(rendered).to have_css('#wallet_registry_refusal.fr-alert--error', text: 'seul son dirigeant peut l’enregistrer')
    end
  end

  context 'when a signed in executive is certified for another company' do
    let(:signed_in) { true }
    let(:answer) { 'dirigeant' }
    let(:violation) { :executive_certified_for_another_organization }
    let(:organization) { build(:organization, siret: '32816124500027') }
    let(:certified_organization) { build(:organization, siret: '80761229600044') }

    it 'names both companies and offers the certification of the organization of the connection' do
      expect(rendered).to have_css('#wallet_registry_refusal', text: "Votre certification de dirigeant porte sur #{certified_organization.name}. Pour enregistrer #{organization.name}, faites-vous certifier comme son dirigeant avec ProConnect.")
      expect(pro_connect_form['action']).to eq('/auth/proconnect_dirigeant')
      expect(hidden_field('siret_hint')).to eq('32816124500027')
    end
  end

  context 'when a signed in public agent answered dirigeant' do
    let(:signed_in) { true }
    let(:answer) { 'dirigeant' }
    let(:violation) { :public_organization_answered_as_executive }
    let(:organization) { build(:organization, siret: '21920023500014') }

    it 'asks to change the answer, without any ProConnect button' do
      expect(rendered).to have_css('#wallet_registry_refusal', text: 'Vous ne pouvez pas enregistrer cette organisation avec ce choix')
      expect(rendered).to have_css('#wallet_registry_refusal', text: 'Changez de réponse et choisissez « Un agent d’une administration ou d’une collectivité »')
      expect(rendered).to have_no_css('form')
      expect(rendered).to have_link('Changer de réponse')
    end
  end

  context 'when the executive verification just failed' do
    let(:signed_in) { true }
    let(:violation) { :executive_certification_required }
    let(:verification) { { 'status' => 'failure', 'reason' => 'siret_outside_siren' } }

    it 'explains the failure rather than the missing certification' do
      expect(rendered).to have_css('#wallet_registry_refusal', text: 'L’entreprise certifiée n’est pas celle de votre connexion')
    end
  end

  context 'when the verification failed for an unknown reason' do
    let(:verification) { { 'status' => 'failure', 'reason' => 'unexpected' } }

    it 'gives the default refusal' do
      expect(rendered).to have_css('#wallet_registry_refusal', text: 'ProConnect n’a pas pu confirmer votre identité')
    end
  end
end
