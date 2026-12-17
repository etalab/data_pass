class WalletRegistry::VerificationSteps
  OVERVIEW = :overview
  DECISION = :decision
  ALL = [OVERVIEW, *WalletRegistry::IdentityVerification::ANNEX_NUMBERS.keys, DECISION].freeze

  attr_reader :current

  def initialize(current)
    @current = ALL.find { |step| step.to_s == current.to_s } || OVERVIEW
  end

  def all
    ALL
  end

  def current?(step)
    step == current
  end

  def point?
    [OVERVIEW, DECISION].exclude?(current)
  end

  def previous
    ALL[index - 1] if index.positive?
  end

  def following
    ALL[index + 1]
  end

  private

  def index
    ALL.index(current)
  end
end
