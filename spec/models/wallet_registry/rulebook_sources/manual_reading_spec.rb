RSpec.describe WalletRegistry::RulebookSources::ManualReading do
  before { WalletRegistry::Rulebook.delete_all }

  let(:reading) { YAML.safe_load_file(described_class::PATH) }
  let(:pid) { reading['rulebooks'].find { |entry| entry['identifier'] == 'pid' } }

  def import(rulebooks)
    Tempfile.create(%w[releve .yml]) do |file|
      file.write(reading.merge('rulebooks' => rulebooks).to_json)
      file.flush
      described_class.import!(file.path)
    end
  end

  def catalog
    WalletRegistry::Rulebook.order(:identifier, :version).map { |rulebook| [rulebook.identifier, rulebook.version, rulebook.retired?] }
  end

  it 'loads every version of the reading, the replaced ones as retired' do
    import(reading['rulebooks'])
    import([pid.merge('retired' => true), pid.merge('version' => '1.8')] + reading['rulebooks'].excluding(pid))

    expect(catalog).to eq([['mdl', 'ARF-3.02', false], ['pid', '1.7', true], ['pid', '1.8', false]])
  end

  it 'gives the same catalog whatever the order of the imports' do
    rulebooks = [pid.merge('retired' => true), pid.merge('version' => '1.8')]
    import(rulebooks)
    import(rulebooks.reverse)

    expect(catalog).to eq([['pid', '1.7', true], ['pid', '1.8', false]])
  end

  it 'reads the type identifier of each format' do
    import([pid])

    expect(WalletRegistry::Rulebook.sole).to have_attributes(format_sd_jwt_vct: 'urn:eudi:pid:1', format_mdoc_doctype: 'eu.europa.ec.eudi.pid.1')
  end

  it 'refuses a version listed twice' do
    expect { import([pid, pid.merge('retired' => true)]) }.to raise_error(described_class::InvalidReading, /pid 1\.7/)
    expect(WalletRegistry::Rulebook.count).to eq(0)
  end

  it 'refuses a format it does not know' do
    expect { import([pid.deep_merge('formats' => { 'jwt_vc_json' => {} })]) }.to raise_error(described_class::InvalidReading, /jwt_vc_json/)
  end

  it 'refuses two versions of a rulebook in service' do
    expect { import([pid, pid.merge('version' => '1.8')]) }.to raise_error(described_class::InvalidReading, /en service.*pid/)
  end
end
