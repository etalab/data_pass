class WalletRegistry::RulebookFormat::SdJwt < WalletRegistry::RulebookFormat
  def format = 'dc+sd-jwt'
  def label = 'SD-JWT VC'
  def meta = { 'vct_values' => [type_identifier] }
  def path_of(rulebook_claim) = rulebook_claim.sd_jwt_path
end
