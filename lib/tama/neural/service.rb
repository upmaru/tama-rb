# frozen_string_literal: true

module Tama
  module Neural
    class Service
      def initialize(http)
        @http = http
      end

      def get_space(slug, headers: {}, timeout: nil)
        @http.validate_namespace!("provision")
        path = "neural/spaces/#{HTTP.segment(slug, "slug")}"
        @http.parse_data(@http.request(:get, path, headers:, timeout:), Space)
      end

      def get_class(space, name, headers: {}, timeout: nil)
        @http.validate_namespace!("provision")
        space_id = space.is_a?(Space) ? space.id : space
        path = "neural/spaces/#{HTTP.segment(space_id, "space_id")}/classes/#{HTTP.segment(name, "name")}"
        @http.parse_data(@http.request(:get, path, headers:, timeout:), Klass)
      end

      def create_class_operation(klass, attributes = nil, headers: {}, timeout: nil, **attribute_keywords)
        @http.validate_namespace!("provision")
        class_id = klass.is_a?(Klass) ? klass.id : klass
        attributes ||= attribute_keywords
        params = attributes.is_a?(OperationParams) ? attributes : OperationParams.parse(attributes)
        path = "neural/classes/#{HTTP.segment(class_id, "class_id")}/operations"
        response = @http.request(:post, path, body: {"operation" => params.to_h}, headers:, timeout:)
        @http.parse_data(response, Operation)
      end
    end
  end
end
