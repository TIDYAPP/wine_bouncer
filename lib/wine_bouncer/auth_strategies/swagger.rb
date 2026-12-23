# typed: strong
# frozen_string_literal: true

module WineBouncer
  module AuthStrategies
    class Swagger < ::WineBouncer::BaseStrategy
      sig { override.returns(T::Boolean) }
      def endpoint_protected?
        has_authorizations? && !!authorization_type_oauth2
      end

      sig { override.returns(T::Boolean) }
      def has_auth_scopes?
        endpoint_protected? && !T.cast(authorization_type_oauth2, T::Array[T.untyped]).empty?
      end

      sig { override.returns(T::Array[Symbol]) }
      def auth_scopes
        authorizations = T.cast(authorization_type_oauth2, T::Array[T::Hash[T.untyped, T.untyped]])
        authorizations.map { |hash| T.cast(hash[:scope], T.any(String, Symbol)).to_sym }
      end

      private

      sig { returns(T::Boolean) }
      def has_authorizations?
        !!endpoint_authorizations
      end

      sig { returns(T.nilable(T.any(FalseClass, T::Hash[T.untyped, T.untyped]))) }
      def endpoint_authorizations
         T.cast(route_options[:authorizations], T.nilable(T.any(FalseClass, T::Hash[T.untyped, T.untyped])))
      end

      sig { returns(T.nilable(T.any(FalseClass, T::Array[T::Hash[T.untyped, T.untyped]]))) }
      def authorization_type_oauth2
        authorizations = T.cast(endpoint_authorizations, T::Hash[T.untyped, T.untyped])
        T.cast(authorizations[:oauth2], T.nilable(T.any(FalseClass, T::Array[T::Hash[T.untyped, T.untyped]])))
      end
    end
  end
end
