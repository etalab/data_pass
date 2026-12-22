class WalletRegistry::RequestedVersionFrozen < StandardError
  def initialize(rulebook, changes)
    super("#{rulebook.identifier} v#{rulebook.version} : cette version est demandée par des utilisations prévues, elle ne peut plus changer (#{changes.join(', ')}). Publiez une nouvelle version.")
  end
end
