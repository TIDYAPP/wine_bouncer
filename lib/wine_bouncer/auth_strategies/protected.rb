# typed: strong
# frozen_string_literal: true

module WineBouncer
  module AuthStrategies
    class Protected < WineBouncer::BaseStrategy
      sig { override.returns(T::Boolean) }
      def endpoint_protected?
        has_authorizations?
      end

      sig { override.returns(T.nilable(T::Boolean)) }
      def has_auth_scopes?
        authorizations = endpoint_authorizations
        authorizations &&
          authorizations.key?(:scopes) &&
          T.cast(authorizations[:scopes], ScopeList).any?
      end

      sig { override.returns(T::Array[Symbol]) }
      def auth_scopes
        authorizations = T.cast(endpoint_authorizations, T::Hash[T.untyped, T.untyped])
        T.cast(authorizations[:scopes], NamedScopeList).map(&:to_sym)
      end

      private

      sig { returns(T::Boolean) }
      def nil_authorizations?
        endpoint_authorizations.nil?
      end

      # returns true if an authorization hash has been found
      # First it checks for the old syntax, then for the new.
      sig { returns(T::Boolean) }
      def has_authorizations?
        (nil_authorizations? || !!endpoint_authorizations) && scope_keys?
      end

      # `oauth2 false` skips the authorization. `oauth2 nil` does not: it asks for the default scopes.
      # nil_authorizations? is used to check against the legacy hash.
      sig { returns(T::Boolean) }
      def scope_keys?
        return true if nil_authorizations?

        authorizations = T.cast(endpoint_authorizations, T::Hash[T.untyped, T.untyped])
        T.cast(authorizations[:scopes], T.nilable(ScopeList)) != [false]
      end

      sig { returns(T.nilable(T.any(FalseClass, T::Hash[T.untyped, T.untyped]))) }
      def endpoint_authorizations
        T.cast(route_options[:auth], T.nilable(T.any(FalseClass, T::Hash[T.untyped, T.untyped])))
      end
    end
  end
end
