class RecordProConnectDirigeantCertification < ApplicationInteractor
  def call
    ActiveRecord::Base.transaction do
      organization_link.update!(dirigeant_verified_at: verification[:verified_at])
      context.executive_certification = record_certification
    end
  end

  private

  def organization_link
    context.user.organizations_users.find_by!(organization: context.organization)
  end

  def record_certification
    WalletRegistry::ExecutiveCertification.create!(
      user: context.user,
      organization: context.organization,
      amr: Array(verification[:amr]),
      certified_at: verification[:verified_at],
      **verification.slice(:siren, :siret, :sub, :acr, :pro_connect_session_id, :identity_provider_id, :authenticated_at)
    )
  end

  def verification
    context.verification
  end
end
