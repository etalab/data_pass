class Molecules::WalletRegistry::IdentityVerificationSummaryComponent < ApplicationComponent
  def initialize(verification:, decisions_open: Verification::WalletRegistryPolicy.decisions_open?)
    @verification = verification
    @decisions_open = decisions_open
  end

  private

  attr_reader :verification, :decisions_open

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

  def lead
    safe_join(lead_sentences, ' ')
  end

  def lead_sentences
    case outcome
    when :non_conforming then non_conforming_sentences
    when :to_verify then [points_sentence(:remaining, :to_verify)]
    else [t('.lead.all_conforming'), (decision_sentence(:register) if decisions_open)].compact
    end
  end

  def non_conforming_sentences
    [
      points_sentence(:non_conforming, :non_conforming),
      (points_sentence(:still_to_verify, :to_verify) if summary[:to_verify].positive?),
      (decision_sentence(:reject) if decisions_open)
    ].compact
  end

  def points_sentence(key, state)
    links = verification.points.select { |point| point.state == state }.map { |point| step_link(t("molecules.wallet_registry.identity_point_component.labels.#{point.key}"), point.key) }

    safe_join([t(".lead.#{key}", count: links.size), ' ', safe_join(links, ', '), '.'])
  end

  def decision_sentence(action)
    safe_join([step_link(t('.lead.go_to_decision'), :decision), ' ', t(".lead.#{action}")])
  end

  def step_link(label, step)
    link_to label, helpers.verification_wallet_registry_request_path(verification.authorization_request, onglet: 'verification', etape: step)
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
