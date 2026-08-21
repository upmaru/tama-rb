# frozen_string_literal: true

module Tama
  module Agentic
    Message = Model.define(
      :id, :identifier, :current_state,
      required: %i[id identifier current_state],
      types: {id: String, identifier: String, current_state: String}
    )
  end
end
