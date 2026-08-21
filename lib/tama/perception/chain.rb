# frozen_string_literal: true

module Tama
  module Perception
    Chain = Model.define(
      :id, :space_id, :name, :slug, :provision_state,
      required: %i[name provision_state],
      types: {id: String, space_id: String, name: String, slug: String, provision_state: String}
    )
  end
end
