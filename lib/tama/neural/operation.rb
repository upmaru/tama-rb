# frozen_string_literal: true

module Tama
  module Neural
    Operation = Model.define(
      :id, :current_state, :class_id, :node_ids,
      required: %i[current_state class_id],
      types: {id: String, current_state: String, class_id: String, node_ids: Array},
      transforms: {
        node_ids: lambda do |value|
          unless value.is_a?(Array) && value.all? { |node_id| node_id.is_a?(String) }
            raise Error::ValidationError, "node_ids must be an array of strings"
          end

          value
        end
      }
    )
  end
end
