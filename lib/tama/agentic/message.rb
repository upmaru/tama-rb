# frozen_string_literal: true

module Tama
  module Agentic
    Message = Model.define(
      :id, :status, :message, :identifier, :current_state,
      required: %i[id],
      types: {id: String, status: String, message: Hash, identifier: String, current_state: String}
    )
  end
end
