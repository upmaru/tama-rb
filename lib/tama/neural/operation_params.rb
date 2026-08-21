# frozen_string_literal: true

module Tama
  module Neural
    OperationParams = Data.define(:chain_ids, :node_type) do
      def initialize(chain_ids:, node_type: nil)
        unless chain_ids.is_a?(Array) && !chain_ids.empty? && chain_ids.all? { |id| id.is_a?(String) && !id.empty? }
          raise Error::ValidationError.new("chain_ids must contain at least one chain ID", errors: {chain_ids: "must contain non-empty strings"})
        end
        unless node_type.nil? || node_type.is_a?(String)
          raise Error::ValidationError.new("node_type must be a string", errors: {node_type: "must be a string"})
        end

        super
      end

      def self.parse(value)
        data = Params.hash(value, "operation")
        new(chain_ids: data["chain_ids"], node_type: data["node_type"])
      end

      def to_h
        {"chain_ids" => chain_ids}.tap { |body| body["node_type"] = node_type unless node_type.nil? }
      end
    end
  end
end
