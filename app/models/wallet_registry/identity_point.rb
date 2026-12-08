WalletRegistry::IdentityPoint = Data.define(:key, :annex_number, :value, :source, :proof, :check) do
  def state
    return :to_verify if check.nil?

    check.conforming? ? :conforming : :non_conforming
  end

  def declared_source?
    WalletRegistry::IdentityVerification::RELIABLE_SOURCES.exclude?(source)
  end
end
