class Molecules::WalletRegistry::RegistrationDecisionComponent < ApplicationComponent
  DOM_ID = 'wallet-registration-decision'.freeze
  OPTIONS_ID = 'wallet-registration-options'.freeze
  MODAL_ID = 'wallet-registration-modal'.freeze
  REMAINING_POINTS_ID = 'wallet-registration-remaining-points'.freeze
  EMAIL_PREVIEW_ID = 'wallet-registration-email-preview'.freeze

  def initialize(verification:, decisions_open: Verification::WalletRegistryPolicy.decisions_open?)
    @verification = verification
    @decisions_open = decisions_open
  end

  def render?
    verification.editable?
  end

  private

  attr_reader :verification, :decisions_open

  delegate :authorization_request, :registrable?, :remaining_points, :points, to: :verification

  def organization
    authorization_request.organization
  end

  def email_preview
    @email_preview ||= WalletRegistryMailer.with(authorization_request:).registration
  end

  def email_preview_text
    (email_preview.text_part || email_preview).body.decoded
  end

  def remaining_point_text(point)
    t(
      '.remaining_point',
      label: t("molecules.wallet_registry.identity_point_component.labels.#{point.key}"),
      state: t(".states.#{point.state}")
    )
  end
end
