# typed: strict
# Not strong: scopes are passed on as a splat, and Sorbet only takes one of unknown size when it is T.untyped.
# frozen_string_literal: true

module WineBouncer
  class OAuth2 < Grape::Middleware::Base
    extend T::Sig
    include Doorkeeper::Helpers::Controller

    ###
    # returns the api context
    ###
    sig { returns(Grape::Endpoint) }
    def context
      T.cast(env['api.endpoint'], Grape::Endpoint)
    end

    ############
    # DoorKeeper stuff.
    ############

    ###
    # Sets and converts a rack request to a ActionDispatch request, which is required for DoorKeeper to function.
    ###
    sig { params(env: T::Hash[T.untyped, T.untyped]).void }
    def doorkeeper_request=(env)
      @_doorkeeper_request = T.let(ActionDispatch::Request.new(env), T.nilable(ActionDispatch::Request))
    end

    ###
    # Returns the request context.
    ###
    sig { returns(T.nilable(ActionDispatch::Request)) }
    def request
      @_doorkeeper_request
    end

    ###
    # Returns true if the doorkeeper token is valid, false otherwise.
    ###
    sig { params(scopes: T.any(String, Symbol)).returns(T.nilable(T::Boolean)) }
    def valid_doorkeeper_token?(*scopes)
      token = doorkeeper_token
      token && token.acceptable?(scopes)
    end

    ############
    # Authorization control.
    ############

    ###
    # returns true if the endpoint is protected, otherwise false
    ###
    sig { returns(T::Boolean) }
    def endpoint_protected?
      T.must(auth_strategy).endpoint_protected?
    end

    ###
    # Returns all auth scopes from an protected endpoint.
    # An empty array if none, otherwise an array of scopes.
    ###
    sig { returns(T::Array[Symbol]) }
    def auth_scopes
      strategy = T.must(auth_strategy)
      return [] unless strategy.has_auth_scopes?
      strategy.auth_scopes
    end

    ###
    # This method handles the authorization, raises errors if authorization has failed.
    ###
    sig { params(scopes: T.any(String, Symbol)).void }
    def doorkeeper_authorize!(*scopes)
      scopes = Doorkeeper.configuration.default_scopes if scopes.empty?
      unless valid_doorkeeper_token?(*T.let(scopes, T.untyped))
        token = doorkeeper_token
        if !token || !token.accessible?
          error = Doorkeeper::OAuth::InvalidTokenResponse.from_access_token(token)
          raise WineBouncer::Errors::OAuthUnauthorizedError, error
        else
          error = Doorkeeper::OAuth::ForbiddenTokenResponse.from_scopes(scopes)
          raise WineBouncer::Errors::OAuthForbiddenError, error
        end
      end
    end

    ############
    # Grape middleware methods
    ############

    ###
    # Before do.
    ###
    sig { void }
    def before
      return if WineBouncer.configuration.disable_block.call

      set_auth_strategy(WineBouncer.configuration.auth_strategy)
      T.must(auth_strategy).api_context = context
      #extend the context with auth methods.
      endpoint = T.cast(context.extend(WineBouncer::AuthMethods), T.all(Grape::Endpoint, WineBouncer::AuthMethods))
      endpoint.protected_endpoint = endpoint_protected?
      return unless endpoint.protected_endpoint?
      self.doorkeeper_request = env # set request for later use.
      doorkeeper_authorize!(*T.let(auth_scopes, T.untyped))
      endpoint.doorkeeper_access_token = doorkeeper_token
    end

    ###
    # Strategy
    ###
    sig { returns(T.nilable(WineBouncer::BaseStrategy)) }
    attr_reader :auth_strategy

    private

    sig { params(strategy: T.any(Symbol, String)).void }
    def set_auth_strategy(strategy)
      # The configuration names the strategy, and an app can bring its own.
      strategy_class = WineBouncer::AuthStrategies.const_get(strategy.to_s.capitalize.to_s) # rubocop:disable Sorbet/ConstantsFromStrings
      strategy_class = T.cast(strategy_class, T.class_of(WineBouncer::BaseStrategy))
      @auth_strategy = T.let(strategy_class.new, T.nilable(WineBouncer::BaseStrategy))
    end
  end
end
