class WalletRegistry::RulebookFormat::Missing
  def offered? = false
  def path_of(_rulebook_claim) = nil
  def credential_for(_rulebook_claims) = nil
end
