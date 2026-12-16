RSpec.describe INSEEPostalAddress do
  subject(:address) { described_class.new(address_payload).to_s }

  context 'with the address of a town hall' do
    let(:address_payload) { { 'numeroVoieEtablissement' => '1', 'typeVoieEtablissement' => 'PL', 'libelleVoieEtablissement' => 'MAURICE GUNSBOURG', 'codePostalEtablissement' => '92140', 'libelleCommuneEtablissement' => 'CLAMART' } }

    it { is_expected.to eq('1 place Maurice Gunsbourg, 92140 Clamart') }
  end

  context 'with small words and a compound town name' do
    let(:address_payload) { { 'numeroVoieEtablissement' => '12', 'typeVoieEtablissement' => 'RUE', 'libelleVoieEtablissement' => 'DE LA REPUBLIQUE', 'codePostalEtablissement' => '26000', 'libelleCommuneEtablissement' => 'VAL-EXEMPLE-SUR-RHONE' } }

    it { is_expected.to eq('12 rue de la Republique, 26000 Val-Exemple-sur-Rhone') }
  end

  context 'with an unknown street type and no number' do
    let(:address_payload) { { 'typeVoieEtablissement' => 'XYZ', 'libelleVoieEtablissement' => 'DES LILAS', 'codePostalEtablissement' => '69003', 'libelleCommuneEtablissement' => 'LYON' } }

    it { is_expected.to eq('xyz des Lilas, 69003 Lyon') }
  end

  context 'with a repetition index' do
    let(:address_payload) { { 'numeroVoieEtablissement' => '12', 'indiceRepetitionEtablissement' => 'B', 'typeVoieEtablissement' => 'RUE', 'libelleVoieEtablissement' => 'DE LA PAIX', 'codePostalEtablissement' => '75002', 'libelleCommuneEtablissement' => 'PARIS' } }

    it { is_expected.to eq('12 bis rue de la Paix, 75002 Paris') }
  end

  context 'without address' do
    let(:address_payload) { nil }

    it { is_expected.to eq('') }
  end

  describe '#known?' do
    subject(:known) { described_class.new(address_payload).known? }

    context 'with a postal code and a town' do
      let(:address_payload) { { 'codePostalEtablissement' => '92140', 'libelleCommuneEtablissement' => 'CLAMART' } }

      it { is_expected.to be true }
    end

    context 'with an address abroad, without French town' do
      let(:address_payload) { { 'libelleVoieEtablissement' => 'BAHNHOFSTRASSE', 'libelleCommuneEtrangerEtablissement' => 'ZURICH' } }

      it { is_expected.to be false }
    end

    context 'with a value withheld by the INSEE' do
      let(:address_payload) { { 'libelleVoieEtablissement' => '[ND]', 'codePostalEtablissement' => '69003', 'libelleCommuneEtablissement' => 'LYON' } }

      it { is_expected.to be false }
    end
  end
end
