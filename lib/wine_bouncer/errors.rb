# typed: strong
# frozen_string_literal: true

module WineBouncer
  module Errors
    class UnconfiguredError < StandardError; end

    class OAuthUnauthorizedError < StandardError
      extend T::Sig

      sig { returns(Doorkeeper::OAuth::ErrorResponse) }
      attr_reader :response

      sig { params(response: Doorkeeper::OAuth::ErrorResponse).void }
      def initialize(response)
        super(response.description)
        @response = response
      end
    end

    class OAuthForbiddenError < StandardError
      extend T::Sig

      sig { returns(Doorkeeper::OAuth::ErrorResponse) }
      attr_reader :response

      sig { params(response: Doorkeeper::OAuth::ErrorResponse).void }
      def initialize(response)
        super(response.description)
        @response = response
      end
    end
  end
end
