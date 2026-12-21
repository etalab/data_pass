class WalletRegistry::VerificationTab
  attr_reader :verification, :steps

  delegate :points, :editable?, :authorization_request, to: :verification

  def initialize(authorization_request, step:, rejected_check: nil)
    @verification = WalletRegistry::RequestVerification.new(authorization_request)
    @steps = WalletRegistry::VerificationSteps.new(step)
    @rejected_check = rejected_check
  end

  def current_point
    verification.point_for(steps.current) if steps.point?
  end

  def check_in_form(point)
    return rejected_check if rejected_check&.point == point.key.to_s

    point.check || WalletRegistry::IdentityCheck.new(point: point.key)
  end

  private

  attr_reader :rejected_check
end
