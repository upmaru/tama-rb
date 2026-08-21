# frozen_string_literal: true

module Tama
  module Perception
    class Service
      def initialize(http)
        @http = http
      end

      def get_chain(space, slug, headers: {}, timeout: nil)
        @http.validate_namespace!("provision")
        space_id = space.is_a?(Neural::Space) ? space.id : space
        path = "perception/spaces/#{HTTP.segment(space_id, "space_id")}/chains/#{HTTP.segment(slug, "slug")}"
        @http.parse_data(@http.request(:get, path, headers:, timeout:), Chain)
      end

      def list_concepts(entity_id, query: {}, headers: {}, timeout: nil)
        @http.validate_namespace!("perception")
        unless query.respond_to?(:each_pair)
          raise Error::ValidationError.new("query must be a hash", errors: {query: "must be a hash"})
        end

        path = "entities/#{HTTP.segment(entity_id, "entity_id")}/concepts"
        response = @http.request(:get, path, query:, headers:, timeout:)
        @http.parse_data(response, Concept, list: true)
      end
    end
  end
end
