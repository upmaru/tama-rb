# frozen_string_literal: true

module Tama
  module Memory
    Entity = Model.define(
      :id, :class_id, :current_state, :identifier,
      required: %i[class_id current_state identifier],
      types: {id: String, class_id: String, current_state: String, identifier: String}
    )
  end
end
