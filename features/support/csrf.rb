Before('@ProtectionCSRF') do
  ActionController::Base.allow_forgery_protection = true
end

After('@ProtectionCSRF') do
  ActionController::Base.allow_forgery_protection = false
end
