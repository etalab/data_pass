class UploadWalletServiceNameProof < ApplicationInteractor
  def call
    return unless authorization_request.is_a?(AuthorizationRequest::RegistreWallet)
    return if chosen_files.none?

    context.authorization_request_params = authorization_request_params.merge(wallet_service_name_proof: chosen_files.map { |file| stored_when_acceptable(file) })
  end

  private

  delegate :authorization_request, :authorization_request_params, to: :context, private: true

  def chosen_files
    Array(authorization_request_params[:wallet_service_name_proof]).grep(ActionDispatch::Http::UploadedFile)
  end

  def stored_when_acceptable(file)
    return file unless AuthorizationRequest::RegistreWallet.wallet_service_name_proof_acceptable?(file)

    ActiveStorage::Blob.create_and_upload!(io: file, filename: file.original_filename, content_type: file.content_type).signed_id
  end
end
