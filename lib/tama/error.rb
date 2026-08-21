# frozen_string_literal: true

module Tama
  class Error < StandardError
    class ConfigurationError < Error; end
    class InvalidNamespaceError < ConfigurationError; end

    class ValidationError < Error
      attr_reader :errors, :status

      def initialize(message = "Validation failed", errors: {}, status: nil)
        @errors = errors
        @status = status
        super(message)
      end
    end

    class HTTPError < Error
      attr_reader :status, :body

      def initialize(message = nil, status:, body: nil)
        @status = status
        @body = body
        super(message || "HTTP request failed with status #{status}")
      end
    end

    class NotFoundError < HTTPError
      def initialize(body: nil)
        super("Resource not found", status: 404, body: body)
      end
    end

    class TransportError < Error
      attr_reader :cause

      def initialize(message = "HTTP transport failed", cause: nil)
        @cause = cause
        super(message)
      end
    end

    class ParseError < Error; end
  end
end
