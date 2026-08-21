# frozen_string_literal: true

module Tama
  module Neural
    Klass = Model.define(
      :id, :space_id, :provision_state, :schema, :name, :description,
      required: %i[provision_state name],
      types: {
        id: String, space_id: String, provision_state: String, schema: Hash,
        name: String, description: String
      }
    )
  end
end
