# frozen_string_literal: true

module Tama
  module Perception
    Concept = Model.define(
      :id, :relation, :content, :generator,
      required: %i[id relation content],
      types: {id: String, relation: String, content: Hash, generator: Generator},
      transforms: {generator: ->(value) { Generator.parse(value) }}
    )

    class << Concept
      alias_method :parse_one, :parse

      def parse(input)
        return input.map { |item| parse_one(item) } if input.is_a?(Array)

        parse_one(input)
      end
    end
  end
end
