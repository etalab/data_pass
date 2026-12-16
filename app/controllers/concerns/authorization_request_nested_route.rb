module AuthorizationRequestNestedRoute
  extend ActiveSupport::Concern

  private

  def extract_authorization_request
    @authorization_request = authorization_request_class.find(params.expect(:authorization_request_id)).decorate
  end
end
