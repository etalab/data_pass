class Molecules::WalletRegistry::IdentityVerificationSummaryComponent < ApplicationComponent
  def initialize(verification:)
    @verification = verification
  end

  private

  attr_reader :verification

  def summary
    @summary ||= verification.summary
  end

  def counts
    t(
      '.counts',
      conforming: t('.conforming', count: summary[:conforming]),
      non_conforming: t('.non_conforming', count: summary[:non_conforming]),
      to_verify: t('.to_verify', count: summary[:to_verify])
    )
  end

  def outcome
    if summary[:non_conforming].positive?
      :non_conforming
    elsif summary[:to_verify].positive?
      :to_verify
    else
      :all_conforming
    end
  end

  def container_classes
    return 'fr-mb-4w' unless verification.editable?

    "fr-alert fr-alert--#{alert_type} fr-alert--sm fr-mb-4w"
  end

  def alert_type
    { non_conforming: :warning, to_verify: :info, all_conforming: :success }.fetch(outcome)
  end
end
