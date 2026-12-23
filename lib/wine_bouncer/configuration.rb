# typed: strong
# frozen_string_literal: true

module WineBouncer
  extend T::Sig

  class Configuration
    extend T::Sig

    sig { params(auth_strategy: T.nilable(T.any(Symbol, String))).returns(T.nilable(T.any(Symbol, String))) }
    attr_writer :auth_strategy

    sig { params(defined_resource_owner: T.nilable(T.proc.returns(T.untyped))).returns(T.nilable(T.proc.returns(T.untyped))) }
    attr_writer :defined_resource_owner

    sig { void }
    def initialize
      @auth_strategy = T.let(nil, T.nilable(T.any(Symbol, String)))
      @defined_resource_owner = T.let(nil, T.nilable(T.proc.returns(T.untyped)))
      @disable_block = T.let(nil, T.nilable(T.proc.returns(T.anything)))
    end

    sig { returns(T.any(Symbol, String)) }
    def auth_strategy
      @auth_strategy || :default
    end

    sig { returns(T::Boolean) }
    def require_strategies
      require "wine_bouncer/auth_strategies/#{auth_strategy}"
    end

    # The block runs on the endpoint, so it can use its methods, like `doorkeeper_access_token`.
    sig { params(block: T.nilable(T.proc.bind(AuthMethods).returns(T.untyped))).returns(T.proc.returns(T.untyped)) }
    def define_resource_owner &block
      raise(ArgumentError, 'define_resource_owner expects a block in the configuration') unless block
      @defined_resource_owner = block
    end

    sig { returns(T.proc.returns(T.untyped)) }
    def defined_resource_owner
      raise(Errors::UnconfiguredError, 'Please define define_resource_owner to configure the resource owner') unless @defined_resource_owner
      @defined_resource_owner
    end

    # when the block evaluates to true, WineBouncer should be disabled
    # if no block is provided, WineBouncer is always enabled
    sig { params(block: T.nilable(T.proc.returns(T.anything))).returns(T.nilable(T.proc.returns(T.anything))) }
    def disable(&block)
      @disable_block = block
    end

    sig { returns(T.proc.returns(T.anything)) }
    def disable_block
      @disable_block || ->() { false }
    end
  end

  @config = T.let(@config, T.nilable(Configuration))

  sig { returns(Configuration) }
  def self.configuration
    @config || raise(Errors::UnconfiguredError.new)
  end

  sig { params(config: Configuration).void }
  def self.configuration=(config)
    @config = config
    @config.require_strategies
  end

  ###
  # Configure block.
  # Requires all strategy specific files.
  ###
  sig { params(_block: T.proc.params(config: Configuration).void).returns(Configuration) }
  def self.configure(&_block)
    yield(config)
    config.require_strategies
    config
  end

  ###
  # Returns a new configuration or existing one.
  ###
  sig { returns(Configuration) }
  def self.config
    @config ||= Configuration.new
  end
  private_class_method :config
end
