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
    expect(rulebook.claims.first.path_for(rulebook.sd_jwt_format)).to eq(['family_name'])
    expect(rulebook.search_text).to eq('carte d etudiant etudiant nom')
  end

  it 'can be run again without duplicating anything' do
    described_class.call(payload)

    expect { described_class.call(payload.merge('name' => 'Carte étudiante')) }.not_to change(WalletRegistry::RulebookClaim, :count)
    expect(WalletRegistry::Rulebook.where(identifier: 'carte_etudiant').pluck(:name)).to eq(['Carte étudiante'])
  end

  it 'refuses a rulebook without any format' do
    expect { described_class.call(payload.except('format_sd_jwt_vct')) }.to raise_error(ActiveRecord::RecordInvalid, /au moins un format/)
  end

  it 'adds a new version without retiring the others' do
    first = described_class.call(payload)
    second = described_class.call(payload.merge('version' => '2'))

    expect(WalletRegistry::Rulebook.available.where(identifier: 'carte_etudiant')).to contain_exactly(first, second)
  end

  it 'retires a version marked as retired without deleting it, and keeps its retirement date' do
    rulebook = described_class.call(payload.merge('retired' => true))
    retired_at = rulebook.retired_at

    expect(described_class.call(payload.merge('retired' => true, 'name' => 'Carte étudiante'))).to have_attributes(id: rulebook.id, retired_at:, name: 'Carte étudiante')
  end

  it 'puts back in service a version no longer marked as retired' do
    rulebook = described_class.call(payload.merge('retired' => true))

    expect(described_class.call(payload)).to have_attributes(id: rulebook.id, retired_at: nil)
  end
end
