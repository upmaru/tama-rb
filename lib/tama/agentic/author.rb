# frozen_string_literal: true

module Tama
  module Agentic
    Author = Data.define(:identifier, :source, :klass) do
      def initialize(identifier:, source:, klass: "actor")
        Params.require_string!({"identifier" => identifier}, "identifier")
        Params.require_string!({"source" => source}, "source")
        Params.require_string!({"class" => klass}, "class")
        super
      end

      def self.parse(value)
        data = Params.hash(value, "author")
        new(identifier: data["identifier"], source: data["source"], klass: data.fetch("class", "actor"))
      end

      def to_h
        {"identifier" => identifier, "source" => source, "class" => klass}
      end
    end
  end
end
