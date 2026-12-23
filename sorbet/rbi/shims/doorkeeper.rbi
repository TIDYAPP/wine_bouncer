# typed: strong

# Signatures for the parts of Doorkeeper this gem calls. Tapioca's RBI has none.

module Doorkeeper
  sig { returns(Doorkeeper::Config) }
  def self.configuration; end
end

class Doorkeeper::Config
  sig { returns(Doorkeeper::OAuth::Scopes) }
  def default_scopes; end
end

class Doorkeeper::OAuth::Scopes
  Elem = type_member { { fixed: String } }

  sig { returns(T::Array[String]) }
  def all; end

  # Delegated to the array it wraps, hence the arguments.
  sig { params(_args: T.anything, _options: T.anything, _block: T.nilable(Proc)).returns(T::Boolean) }
  def empty?(*_args, **_options, &_block); end
end

# The model for access tokens. An app can bring its own class, which then includes this module.
module Doorkeeper::AccessTokenMixin
  include Kernel

  sig { params(scopes: T::Enumerable[T.any(String, Symbol)]).returns(T::Boolean) }
  def acceptable?(scopes); end

  # A database column. Its type is that of the primary key of the app's users.
  sig { returns(T.nilable(T.any(Integer, String))) }
  def resource_owner_id; end
end

module Doorkeeper::Models::Accessible
  sig { returns(T::Boolean) }
  def accessible?; end
end

module Doorkeeper::Helpers::Controller
  private

  sig { returns(T.nilable(Doorkeeper::AccessTokenMixin)) }
  def doorkeeper_token; end
end

class Doorkeeper::OAuth::ErrorResponse
  # Delegated to the error it wraps, hence the arguments.
  sig { params(_args: T.anything, _options: T.anything, _block: T.nilable(Proc)).returns(T.nilable(String)) }
  def description(*_args, **_options, &_block); end
end

class Doorkeeper::OAuth::InvalidTokenResponse
  sig do
    params(access_token: T.nilable(Doorkeeper::AccessTokenMixin), attributes: T::Hash[Symbol, T.anything])
      .returns(Doorkeeper::OAuth::InvalidTokenResponse)
  end
  def self.from_access_token(access_token, attributes = {}); end
end

class Doorkeeper::OAuth::ForbiddenTokenResponse
  sig do
    params(scopes: T::Enumerable[T.any(String, Symbol)], attributes: T::Hash[Symbol, T.anything])
      .returns(Doorkeeper::OAuth::ForbiddenTokenResponse)
  end
  def self.from_scopes(scopes, attributes = {}); end
end
