# frozen_string_literal: true

module Tama
  module Agentic
    class Service
      def initialize(http)
        @http = http
      end

      def create_message(attributes = nil, stream: false, callback: nil, headers: {}, timeout: nil, **attribute_keywords, &block)
        @http.validate_namespace!("agentic")
        attributes ||= attribute_keywords
        params = attributes.is_a?(MessageParams) ? attributes : MessageParams.parse(attributes)
        handler = callback || block

        if stream
          raise Error::ValidationError, "A callback or block is required when streaming" unless handler.respond_to?(:call)

          create_stream(params, handler, headers:, timeout:)
        else
          response = @http.request(
            :post,
            "messages",
            body: {"stream" => false, "message" => params.to_h},
            headers:,
            timeout:
          )
          @http.parse_data(response, Message)
        end
      end

      private

      def create_stream(params, handler, headers:, timeout:)
        parser = SSEParser.new(handler)
        stream_headers = {"Accept" => "text/event-stream"}.merge(headers)
        response = @http.request(
          :post,
          "messages",
          body: {"stream" => true, "message" => params.to_h},
          headers: stream_headers,
          timeout:
        ) { |chunk, *| parser.feed(chunk) }
        @http.check_status!(response)
        parser.finish
        response
      end
    end
  end
end
