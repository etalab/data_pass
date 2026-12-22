module WalletVerificationHelper
  def wallet_verification_step_label(step)
    case step
    when :overview, :decision then t("verification.wallet_registry_requests.identity_verification.#{step}.title")
    else t("molecules.wallet_registry.identity_point_component.labels.#{step}")
    end
  end

  def wallet_verification_decision_hint(verification)
    summary = verification.summary
    return t('verification.wallet_registry_requests.identity_verification.decision.hint.all_conforming') if verification.registrable?
    return t('verification.wallet_registry_requests.identity_verification.decision.hint.to_verify', count: summary[:to_verify]) if summary[:non_conforming].zero?

    [t('verification.wallet_registry_requests.identity_verification.decision.hint.non_conforming', count: summary[:non_conforming]), (t('verification.wallet_registry_requests.identity_verification.decision.hint.still_to_verify', count: summary[:to_verify]) if summary[:to_verify].positive?)].compact.join(' ')
  end
end
