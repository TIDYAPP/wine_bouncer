# typed: strong
# frozen_string_literal: true

module WineBouncer
  module Extension
    extend T::Sig

    sig do
      params(scopes: T.nilable(T.any(String, Symbol, FalseClass)))
        .returns(T::Hash[Symbol, T::Array[T::Hash[Symbol, T.nilable(T.any(String, Symbol, FalseClass))]]])
    end
    def oauth2(*scopes)
      scopes = Doorkeeper.configuration.default_scopes.all if scopes.all? { |x| x.nil? }
      description = if respond_to?(:route_setting) # >= grape-0.10.0
                      T.bind(self, Grape::DSL::Settings)
                      T.must(route_setting(:description) || route_setting(:description, {}))
                    else
                      @last_description ||= T.let({}, T.nilable(T::Hash[T.untyped, T.untyped]))
                    end
      # case WineBouncer.configuration.auth_strategy
      # when :default
      description[:auth] = { scopes: scopes }
      # when :swagger
      description[:authorizations] = { oauth2: scopes.map { |x| { scope: x } } }
      # end
    end

    # Grape::API::Instance is defined in grape 1.2.0 or above
    grape_api = defined?(Grape::API::Instance) ? Grape::API::Instance : Grape::API
    grape_api.extend self
  end
end
