# typed: strong

# Signatures for the parts of Grape this gem calls. Tapioca's RBI has none.

class Grape::Endpoint
  sig { returns(T::Hash[T.untyped, T.untyped]) }
  def options; end
end

class Grape::Middleware::Base
  sig { returns(T::Hash[T.untyped, T.untyped]) }
  def env; end
end

module Grape::DSL::Settings
  sig do
    params(key: Symbol, value: T.nilable(T::Hash[T.untyped, T.untyped]))
      .returns(T.nilable(T::Hash[T.untyped, T.untyped]))
  end
  def route_setting(key, value = nil); end
end
