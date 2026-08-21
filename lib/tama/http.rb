# frozen_string_literal: true

require "cgi"
require "faraday"
require "faraday/retry"
require "json"
require "uri"

module Tama
  class HTTP
    RETRY_STATUSES = [429, 500, 502, 503, 504].freeze

    attr_reader :base_uri, :connection

    def initialize(base_url:, headers:, timeout:, retries:, connection: nil)
      @base_uri = parse_base_url(base_url)
      @headers = Faraday::Utils::Headers.new(headers)
      @timeout = validate_timeout(timeout)
      @retries = validate_retries(retries)
      unless connection.nil? || connection.respond_to?(:run_request)
        raise Error::ConfigurationError, "connection must be a Faraday-compatible connection"
      end

      @connection = connection || build_connection
    end

    def namespace!
      segments = base_uri.path.split("/").reject(&:empty?)
      raise Error::ConfigurationError, "Base URL must end with an operation namespace" if segments.empty?

      segments.last
    end

    def validate_namespace!(*allowed)
      namespace = namespace!
      return if allowed.include?(namespace)

      raise Error::InvalidNamespaceError,
        "Invalid client namespace. Expected one of #{allowed.inspect}, got #{namespace.inspect}"
    end

    def request(method, path, body: nil, query: nil, headers: {}, timeout: nil, &on_data)
      connection.run_request(method, absolute_url(path), body, merged_headers(headers)) do |request|
        request.options.timeout = validate_timeout(timeout || @timeout)
        request.options.on_data = on_data if on_data
        query&.each_pair { |key, value| request.params[key] = value }
      end
    rescue Error
      raise
    rescue Faraday::Error => e
      raise Error::TransportError.new(e.message, cause: e)
    end

    def parse_data(response, model, list: false)
      check_status!(response)
      document = parse_json(response.body)
      raise Error::ParseError, "Response JSON must be an object with a data key" unless document.is_a?(Hash) && document.key?("data")

      data = document["data"]
      if list
        raise Error::ParseError, "Response data must be an array" unless data.is_a?(Array)

        data.map { |item| model.parse(item) }
      else
        model.parse(data)
      end
    end

    def parse_body(response, model)
      check_status!(response)
      model.parse(parse_json(response.body))
    end

    def check_status!(response)
      status = response.status.to_i
      return response if status.between?(200, 299)

      body = parse_error_body(response.body)
      raise Error::NotFoundError.new(body:) if status == 404
      if status == 422
        errors = (body.is_a?(Hash) && body.key?("errors")) ? body["errors"] : body
        raise Error::ValidationError.new("API validation failed", errors:, status:)
      end

      raise Error::HTTPError.new(status:, body:)
    end

    def self.segment(value, name)
      unless value.is_a?(String) && !value.empty?
        raise Error::ValidationError.new("#{name} must be a non-empty string", errors: {name => "must be a non-empty string"})
      end

      CGI.escape(value).gsub("+", "%20")
    end

    private

    def parse_base_url(value)
      raise Error::ConfigurationError, "base_url must be a string" unless value.is_a?(String) && !value.empty?

      uri = URI.parse(value)
      unless %w[http https].include?(uri.scheme) && uri.host && !uri.host.empty?
        raise Error::ConfigurationError, "base_url must be an absolute HTTP(S) URL"
      end
      unless uri.port.between?(1, 65_535)
        raise Error::ConfigurationError, "base_url port must be between 1 and 65535"
      end

      uri.path = "/" if uri.path.empty?
      uri
    rescue URI::InvalidURIError => e
      raise Error::ConfigurationError, "Invalid base_url: #{e.message}"
    end

    def validate_timeout(value)
      return value if value.is_a?(Numeric) && value.positive?

      raise Error::ConfigurationError, "timeout must be a positive number"
    end

    def validate_retries(value)
      return value if value.is_a?(Integer) && value >= 0

      raise Error::ConfigurationError, "retries must be a non-negative integer"
    end

    def build_connection
      Faraday.new do |faraday|
        faraday.request :json
        faraday.request :retry, max: @retries, retry_statuses: RETRY_STATUSES
        faraday.adapter Faraday.default_adapter
      end
    end

    def absolute_url(path)
      uri = base_uri.dup
      base_path = uri.path.sub(%r{/+\z}, "")
      endpoint = path.sub(%r{\A/+}, "")
      uri.path = "#{base_path}/#{endpoint}"
      uri.query = nil
      uri.fragment = nil
      uri.to_s
    end

    def merged_headers(headers)
      @headers.merge(headers).tap do |merged|
        merged["Accept"] ||= "application/json"
      end
    end

    def parse_json(body)
      return body if body.is_a?(Hash) || body.is_a?(Array)
      raise Error::ParseError, "Response body must contain JSON" unless body.is_a?(String) && !body.empty?

      JSON.parse(body)
    rescue JSON::ParserError => e
      raise Error::ParseError, "Malformed JSON response: #{e.message}"
    end

    def parse_error_body(body)
      return body unless body.is_a?(String)
      return body if body.empty?

      JSON.parse(body)
    rescue JSON::ParserError
      body
    end
  end
end
