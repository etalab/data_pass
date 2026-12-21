RSpec.describe WalletRegistry::ImportRulebook do
  let(:payload) do
    {
      'source' => 'national',
      'identifier' => 'carte_etudiant',
      'version' => '1',
      'name' => 'Carte d’étudiant',
      'keywords' => 'étudiant',
      'provisional' => true,
      'source_details' => { 'method' => 'manual' },
      'format_sd_jwt_vct' => 'urn:fr:etudiant:1',
      'claims' => [
        { 'identifier' => 'family_name', 'label' => 'Nom', 'requirement' => 'mandatory', 'group_name' => 'Identité', 'position' => 1, 'sd_jwt_path' => ['family_name'] }
      ]
    }
  end

  it 'creates the rulebook, its formats, its data and their paths' do
    rulebook = described_class.call(payload)

    expect(rulebook.formats.map(&:meta)).to eq([{ 'vct_values' => ['urn:fr:etudiant:1'] }])
    expect(rulebook.formats.sole.path_of(rulebook.claims.first)).to eq(['family_name'])
  end

  it 'can be run again without duplicating anything' do
    described_class.call(payload)

    expect { described_class.call(payload.merge('name' => 'Carte étudiante')) }.not_to change(WalletRegistry::RulebookClaim, :count)
    expect(WalletRegistry::Rulebook.where(identifier: 'carte_etudiant').pluck(:name)).to eq(['Carte étudiante'])
  end

  it 'deletes the data no longer in the payload' do
    described_class.call(payload)
    renamed_claim = payload['claims'].first.merge('identifier' => 'last_name')

    rulebook = described_class.call(payload.merge('claims' => [renamed_claim]))

    expect(rulebook.claims.pluck(:identifier)).to eq(['last_name'])
  end

  context 'when an intended use requests the version' do
    let(:rulebook) { described_class.call(payload) }

    before do
      use = create(:authorization_request, :registre_wallet, fill_all_attributes: true).wallet_intended_uses.first
      use.add_rulebook(rulebook).claim_ids = rulebook.claims.ids
      use.save!
    end

    it 'imports the same version again without changing anything' do
      expect { described_class.call(payload) }.not_to raise_error
    end

    it 'refuses to delete a data, and keeps the rulebook as it was' do
      renamed_claim = payload['claims'].first.merge('identifier' => 'last_name')

      expect { described_class.call(payload.merge('name' => 'Carte étudiante', 'claims' => [renamed_claim])) }
        .to raise_error(WalletRegistry::RequestedVersionFrozen, /carte_etudiant v1/)
      expect(rulebook.reload).to have_attributes(name: 'Carte d’étudiant', claims: [have_attributes(identifier: 'family_name')])
    end

    it 'refuses to change a path' do
      moved_claim = payload['claims'].first.merge('sd_jwt_path' => ['surname'])

      expect { described_class.call(payload.merge('claims' => [moved_claim])) }.to raise_error(WalletRegistry::RequestedVersionFrozen, /\(sd_jwt_path\)/)
    end

    it 'accepts a new version of the same rulebook' do
      expect { described_class.call(payload.merge('version' => '2', 'name' => 'Carte étudiante')) }.to change(WalletRegistry::Rulebook, :count).by(1)
    end
  end

  it 'refuses a rulebook without any format' do
    expect { described_class.call(payload.except('format_sd_jwt_vct')) }.to raise_error(ActiveRecord::RecordInvalid, /au moins un format/)
  end

  it 'adds a new version without retiring the others' do
    first = described_class.call(payload)
    second = described_class.call(payload.merge('version' => '2'))

    expect(WalletRegistry::Rulebook.available.where(identifier: 'carte_etudiant')).to contain_exactly(first, second)
  end

  it 'puts back in service a retired version' do
    rulebook = described_class.call(payload)
    rulebook.update!(retired_at: Time.current)

    expect(described_class.call(payload)).to have_attributes(id: rulebook.id, retired_at: nil)
  end
end
