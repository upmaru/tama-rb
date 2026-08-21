# frozen_string_literal: true

module Tama
  module Agentic
    Thread = Data.define(:identifier, :klass) do
      def initialize(identifier:, klass: "thread")
        Params.require_string!({"identifier" => identifier}, "identifier")
        Params.require_string!({"class" => klass}, "class")
        super
      end

      def self.parse(value)
        data = Params.hash(value, "thread")
        new(identifier: data["identifier"], klass: data.fetch("class", "thread"))
      end

      def to_h
        {"identifier" => identifier, "class" => klass}
      end
    end
  end
end
