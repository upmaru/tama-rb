# frozen_string_literal: true

module Tama
  module Neural
    Space = Model.define(
      :id, :name, :slug, :type, :provision_state,
      required: %i[name type provision_state],
      types: {id: String, name: String, slug: String, type: String, provision_state: String}
    )
  end
end
