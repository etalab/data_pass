RSpec.describe WalletRegistry::RulebookSources::ManualReading do
  before { WalletRegistry::Rulebook.delete_all }

  let(:reading) { YAML.safe_load_file(described_class::PATH) }
  let(:pid) { reading['rulebooks'].find { |entry| entry['identifier'] == 'pid' } }
  let(:mdl) { reading['rulebooks'].find { |entry| entry['identifier'] == 'mdl' } }

  def import(rulebooks)
    Tempfile.create(%w[releve .yml]) do |file|
      file.write(reading.merge('rulebooks' => rulebooks).to_json)
      file.flush
      described_class.import!(file.path)
    end
  end

  def catalog
    WalletRegistry::Rulebook.order(:identifier, :version).map { |rulebook| [rulebook.identifier, rulebook.version, rulebook.retired_at.present?] }
  end

  it 'retires the versions no longer in the reading, without deleting them' do
    import([pid, mdl])
    import([pid.merge('version' => '1.8'), mdl])

    expect(catalog).to eq([['mdl', 'ARF-3.02', false], ['pid', '1.7', true], ['pid', '1.8', false]])
  end

  it 'puts back in service a version back in the reading' do
    import([pid, mdl])
    import([pid.merge('version' => '1.8'), mdl])
    import([pid, mdl])

    expect(catalog).to eq([['mdl', 'ARF-3.02', false], ['pid', '1.7', false], ['pid', '1.8', true]])
  end

  it 'keeps the retirement date of a version already retired' do
    import([pid])
    import([pid.merge('version' => '1.8')])

    expect { import([pid.merge('version' => '1.9')]) }.not_to(change { WalletRegistry::Rulebook.find_by!(version: '1.7').retired_at })
  end

  it 'leaves the rulebooks of the other sources in service' do
    other = WalletRegistry::ImportRulebook.call(pid.merge('source' => 'national', 'claims' => []).except('groups'))
    import([mdl])

    expect(other.reload.retired_at).to be_nil
  end

  it 'reads the type identifier of each format' do
    import([pid])

    expect(WalletRegistry::Rulebook.sole).to have_attributes(format_sd_jwt_vct: 'urn:eudi:pid:1', format_mdoc_doctype: 'eu.europa.ec.eudi.pid.1')
  end

  it 'loads nothing when one rulebook of the reading is invalid' do
    expect { import([pid, mdl.except('format_mdoc_doctype')]) }.to raise_error(ActiveRecord::RecordInvalid)
    expect(WalletRegistry::Rulebook.count).to eq(0)
  end

  it 'refuses a rulebook key that is not a column' do
    misspelled = pid.except('format_sd_jwt_vct').merge('format_sd_jwt_vcts' => 'urn:eudi:pid:1')

    expect { import([misspelled]) }.to raise_error(ActiveModel::UnknownAttributeError, /format_sd_jwt_vcts/)
    expect(WalletRegistry::Rulebook.count).to eq(0)
  end

  it 'refuses a data key that is not a column' do
    claim = pid['groups'].first['claims'].first
    misspelled = claim.except('sd_jwt_path').merge('sd_jwt_paths' => claim['sd_jwt_path'])
    groups = [pid['groups'].first.merge('claims' => [misspelled])]

    expect { import([pid.merge('groups' => groups)]) }.to raise_error(ActiveModel::UnknownAttributeError, /sd_jwt_paths/)
  end

  it 'empties in base what the reading no longer gives' do
    import([mdl])
    claim = mdl['groups'].first['claims'].first
    groups = [mdl['groups'].first.merge('claims' => [claim.except('description')])]

    import([mdl.except('provisional_note').merge('groups' => groups)])

    rulebook = WalletRegistry::Rulebook.sole
    expect(rulebook.provisional_note).to be_nil
    expect(rulebook.claims.sole.description).to be_nil
  end

  it 'refuses two versions of a rulebook, or the same version twice' do
    expect { import([pid, pid.merge('version' => '1.8')]) }.to raise_error(described_class::InvalidReading, /en service.*pid/)
    expect { import([pid, pid]) }.to raise_error(described_class::InvalidReading, /en service.*pid/)
  end
end
