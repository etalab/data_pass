module Molecules::WalletRegistry::WalletIdentityPreviewData
  CLAMART_SIRET = '21920023500014'.freeze
  NON_DIFFUSIBLE_SIRET = '99900002000019'.freeze
  UNSAVED_REQUEST_ID = 0

  private

  def verification_for(siret, state: 'submitted', **attributes)
    authorization_request = AuthorizationRequest::RegistreWallet.new(
      id: UNSAVED_REQUEST_ID,
      organization: Organization.find_by!(legal_entity_id: siret),
      form_uid: 'registre-wallet',
      state:,
      applicant: User.find_by!(email: 'dem-commune@yopmail.com'),
      wallet_service_name: 'Vélocité Libre-service',
      **attributes
    )
    AuthorizationRequestIdentity.new(authorization_request).copy_from_organization

    WalletRegistry::RequestVerification.new(authorization_request)
  end

  def point_of(verification, key, check: nil)
    point = verification.points.find { |identity_point| identity_point.key == key }

    check ? point.with(check:) : point
  end

  def verifier_check(point, result, reason: nil, fingerprint: nil)
    WalletRegistry::IdentityCheck.new(
      point: point.to_s,
      result:,
      reason:,
      fingerprint:,
      user: User.find_by!(email: 'verificateur-wallet@yopmail.com'),
      created_at: Time.zone.now.change(hour: 14, min: 30)
    )
  end
end
