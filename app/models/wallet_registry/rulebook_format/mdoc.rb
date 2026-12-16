class WalletRegistry::RulebookFormat::Mdoc < WalletRegistry::RulebookFormat
  def format = 'mso_mdoc'
  def label = 'mdoc'
  def meta = { 'doctype_value' => type_identifier }
  def path_of(rulebook_claim) = rulebook_claim.mdoc_path
end
