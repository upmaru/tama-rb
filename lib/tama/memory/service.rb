# frozen_string_literal: true

module Tama
  module Memory
    class Service
      def initialize(http)
        @http = http
      end

      def create_entity(klass, attributes = nil, headers: {}, timeout: nil, **attribute_keywords)
        @http.validate_namespace!("ingest")
        class_id = klass.is_a?(Neural::Klass) ? klass.id : klass
        attributes ||= attribute_keywords
        params = attributes.is_a?(EntityParams) ? attributes : EntityParams.parse(attributes)
        path = "memory/classes/#{HTTP.segment(class_id, "class_id")}/entities"
        response = @http.request(:post, path, body: {"entity" => params.to_h}, headers:, timeout:)
        @http.parse_data(response, Entity)
      end
    end
  end
end
