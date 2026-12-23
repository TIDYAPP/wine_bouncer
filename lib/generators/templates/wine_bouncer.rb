# typed: strong
# frozen_string_literal: true

WineBouncer.configure do |config|
  config.auth_strategy = :default

  config.define_resource_owner do
    token = doorkeeper_access_token
    User.find(token.resource_owner_id) if token
  end
end
