module AuthorizationOrRequestContext
  extend ActiveSupport::Concern

  included do
    helper DemandesHabilitations::CommonHelper

    before_action :extract_authorization_or_request
    decorates_assigned :authorization_request, :authorization
  end

  private

  def extract_authorization_or_request
    if params[:authorization_id].present?
      @authorization = Authorization.find(params.expect(:authorization_id))
      @authorization_request = @authorization.request
    else
      @authorization_request = AuthorizationRequest.find(params.expect(:authorization_request_id))
    end
  end

  def definition
    @authorization_request&.definition
  end

  def layout_name
    return 'authorization_with_tabs' if @authorization.present?

    'authorization_request_with_tabs'
  end
end
