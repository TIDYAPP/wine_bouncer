# typed: strong
# frozen_string_literal: true

module WineBouncer
  class BaseStrategy
    extend T::Sig
    extend T::Helpers

    abstract!

    # What `auth: { scopes: ... }` can hold. `oauth2 false` makes it [false], and `oauth2 nil` can leave a nil.
    ScopeList = T.type_alias do
      T.any(T::Array[T.nilable(T.any(String, Symbol, FalseClass))],
            T::Set[T.nilable(T.any(String, Symbol, FalseClass))],
            Doorkeeper::OAuth::Scopes)
    end

    # The same, once has_auth_scopes? has said that there are scopes.
    NamedScopeList = T.type_alias do
      T.any(T::Array[T.any(String, Symbol)], T::Set[T.any(String, Symbol)], Doorkeeper::OAuth::Scopes)
    end

    sig { returns(T.nilable(Grape::Endpoint)) }
    attr_accessor :api_context

    sig { void }
    def initialize
      @api_context = T.let(nil, T.nilable(Grape::Endpoint))
    end

    # Whether the endpoint needs a token.
    sig { abstract.returns(T::Boolean) }
    def endpoint_protected?; end

    # Whether the endpoint asks for scopes of its own.
    sig { abstract.returns(T.nilable(T::Boolean)) }
    def has_auth_scopes?; end

    # The scopes of the endpoint. Only called when has_auth_scopes? is true.
    sig { abstract.returns(T::Array[Symbol]) }
    def auth_scopes; end

    private

    # What the endpoint was described with: `desc`, `oauth2` and the options of the route.
    sig { returns(T::Hash[T.untyped, T.untyped]) }
    def route_options
      T.cast(T.must(api_context).options[:route_options], T::Hash[T.untyped, T.untyped])
    end
  end
end
