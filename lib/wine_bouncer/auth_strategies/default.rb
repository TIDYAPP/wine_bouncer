# typed: strong
# frozen_string_literal: true

module WineBouncer
  module AuthStrategies
    class Default < ::WineBouncer::BaseStrategy
      # `oauth2 false` makes the scopes [false], and leaves the endpoint public.
      sig { override.returns(T::Boolean) }
      def endpoint_protected?
        authorizations = endpoint_authorizations
        !!authorizations && T.cast(authorizations[:scopes], T.nilable(ScopeList)) != [false]
      end

      sig { override.returns(T::Boolean) }
      def has_auth_scopes?
        authorizations = endpoint_authorizations
        !!authorizations &&
            endpoint_protected? &&
            authorizations.key?(:scopes) &&
            !T.cast(authorizations[:scopes], ScopeList).empty?
      end

      sig { override.returns(T::Array[Symbol]) }
      def auth_scopes
        authorizations = T.cast(endpoint_authorizations, T::Hash[T.untyped, T.untyped])
        T.cast(authorizations[:scopes], NamedScopeList).map(&:to_sym)
      end

      private

      sig { returns(T.nilable(T.any(FalseClass, T::Hash[T.untyped, T.untyped]))) }
      def endpoint_authorizations
          T.cast(route_options[:auth], T.nilable(T.any(FalseClass, T::Hash[T.untyped, T.untyped])))
      end
    end
  end
end
