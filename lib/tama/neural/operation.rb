# frozen_string_literal: true

module Tama
  module Neural
    Operation = Model.define(
      :id, :current_state, :class_id, :node_ids,
      required: %i[current_state class_id],
      types: {id: String, current_state: String, class_id: String, node_ids: Array}
    )
  end
end
