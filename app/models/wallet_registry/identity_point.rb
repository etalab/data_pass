WalletRegistry::IdentityPoint = Data.define(:key, :annex_number, :value, :source, :proof, :fingerprint, :check) do
  def self.fingerprint_of(*judged_values)
    Digest::SHA256.hexdigest(judged_values.to_json)
  end

  def state
    return :to_verify if check.nil?

    check.conforming? ? :conforming : :non_conforming
  end

  def declared_source?
    WalletRegistry::IdentityVerification::RELIABLE_SOURCES.exclude?(source)
  end
end
