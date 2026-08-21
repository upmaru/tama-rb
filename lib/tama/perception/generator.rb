# frozen_string_literal: true

module Tama
  module Perception
    Generator = Model.define(
      :type, :reference, :parameters,
      required: %i[type reference parameters],
      types: {type: Symbol, reference: String, parameters: Hash},
      transforms: {
        type: lambda do |value|
          type = value.to_sym
          raise Error::ValidationError, "generator type must be model or module" unless %i[model module].include?(type)

          type
        end
      }
    )
  end
end
