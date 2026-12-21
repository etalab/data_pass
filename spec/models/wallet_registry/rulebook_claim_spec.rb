RSpec.describe WalletRegistry::RulebookClaim do
  before { WalletRegistry::RulebookSources::ManualReading.import! }

  let(:rulebook) { WalletRegistry::Rulebook.find_by!(identifier: 'pid') }
  let(:claim) { rulebook.claims.find_by!(identifier: 'family_name') }

  def request_the_rulebook
    use = create(:authorization_request, :registre_wallet, fill_all_attributes: true).wallet_intended_uses.first
    use.add_rulebook(rulebook).claim_ids = [claim.id]
    use.save!
  end

  context 'when no intended use requests its version' do
    it 'can change and be deleted' do
      claim.update!(label: 'Nom de famille')

      expect { claim.destroy! }.to change(described_class, :count).by(-1)
    end
  end

  context 'when an intended use requests its version' do
    before { request_the_rulebook }

    it 'refuses to change what the organization agreed to, and keeps the data as it was' do
      expect { claim.update!(label: 'Nom de famille') }.to raise_error(WalletRegistry::RequestedVersionFrozen, /pid v.*\(label\)/)
      expect(described_class.find(claim.id).label).to eq('Nom')
    end

    it 'refuses to change what the registration publishes' do
      expect { claim.update!(sd_jwt_path: %w[name]) }.to raise_error(WalletRegistry::RequestedVersionFrozen, /\(sd_jwt_path\)/)
    end

    it 'refuses to move a data out of the version, even to a version nobody requested' do
      unrequested = WalletRegistry::ImportRulebook.call(
        'source' => 'national', 'identifier' => 'carte_etudiant', 'version' => '1', 'name' => 'Carte d’étudiant', 'format_sd_jwt_vct' => 'urn:fr:etudiant:1',
        'claims' => [{ 'identifier' => 'student_id', 'label' => 'Numéro', 'requirement' => 'mandatory', 'group_name' => 'Identité', 'position' => 1 }]
      )

      expect { claim.update!(rulebook_id: unrequested.id, identifier: 'moved_name') }.to raise_error(WalletRegistry::RequestedVersionFrozen, /rulebook_id/)
    end

    it 'refuses to delete a data, even one nobody requested' do
      other_claim = rulebook.claims.find_by!(identifier: 'birth_date')

      expect { other_claim.destroy! }.to raise_error(WalletRegistry::RequestedVersionFrozen, /suppression d’une donnée/)
    end

    it 'refuses to add a data to the version' do
      expect { rulebook.claims.create!(identifier: 'nickname', label: 'Pseudo', requirement: 'optional_by_issuer', group_name: 'Identité', position: 99) }
        .to raise_error(WalletRegistry::RequestedVersionFrozen, /ajout d’une donnée/)
    end

    it 'accepts a save that changes nothing' do
      expect { claim.update!(label: claim.label) }.not_to raise_error
    end
  end
end
