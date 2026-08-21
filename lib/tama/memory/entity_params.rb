# frozen_string_literal: true

module Tama
  module Memory
    EntityParams = Data.define(:identifier, :record, :validate_record) do
      def initialize(identifier:, record:, validate_record: true)
        unless identifier.is_a?(String) && !identifier.empty?
          raise Error::ValidationError.new("identifier is required", errors: {identifier: "must be a non-empty string"})
        end
        unless record.is_a?(Hash)
          raise Error::ValidationError.new("record is required", errors: {record: "must be a hash"})
        end
        unless [true, false].include?(validate_record)
          raise Error::ValidationError.new("validate_record must be boolean", errors: {validate_record: "must be boolean"})
        end

        super
      end

      def self.parse(value)
        data = Params.hash(value, "entity")
        new(
          identifier: data["identifier"],
          record: data["record"],
          validate_record: data.fetch("validate_record", true)
        )
      end

      def to_h
        {"identifier" => identifier, "record" => record, "validate_record" => validate_record}
      end
    end
  end
end
