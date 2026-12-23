# typed: strong
# frozen_string_literal: true

module WineBouncer
  module AuthMethods
    extend T::Sig

    sig { params(protected: T.nilable(T::Boolean)).void }
    def protected_endpoint=(protected)
      @protected_endpoint = T.let(protected, T.nilable(T::Boolean))
    end

    sig { returns(T::Boolean) }
    def protected_endpoint?
      @protected_endpoint || false
    end

    # Whatever the app's define_resource_owner block returns.
    sig { returns(T.untyped) }
    def resource_owner
       instance_eval(&WineBouncer.configuration.defined_resource_owner)
    end

    sig { returns(T::Boolean) }
    def client_credential_token?
      has_doorkeeper_token? && T.must(doorkeeper_access_token).resource_owner_id.nil?
    end

    sig { returns(T.nilable(Doorkeeper::AccessTokenMixin)) }
    def doorkeeper_access_token
      @_doorkeeper_access_token
    end

    sig { params(token: T.nilable(Doorkeeper::AccessTokenMixin)).void }
    def doorkeeper_access_token=(token)
      @_doorkeeper_access_token = T.let(token, T.nilable(Doorkeeper::AccessTokenMixin))
    end

    sig { returns(T::Boolean) }
    def has_doorkeeper_token?
      !@_doorkeeper_access_token.nil?
    end

    sig { returns(T::Boolean) }
    def has_resource_owner?
      has_doorkeeper_token? && !!T.must(doorkeeper_access_token).resource_owner_id
    end
  end
end
