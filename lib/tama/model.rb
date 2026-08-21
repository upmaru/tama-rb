# frozen_string_literal: true

require "json"

module Tama
  module Model
    module_function

    def define(*fields, required: [], types: {}, defaults: {}, transforms: {})
      Class.new(Data.define(*fields)) do
        define_singleton_method(:fields) { fields }

        define_method(:initialize) do |**attributes|
          unknown = attributes.keys - fields
          unless unknown.empty?
            raise Tama::Error::ValidationError.new("Unknown attributes: #{unknown.join(", ")}", errors: {attributes: unknown})
          end

          values = fields.to_h { |field| [field, attributes.fetch(field, defaults.fetch(field, nil))] }
          Tama::Model.validate!(values, required:, types:, name: self.class.name)
          super(**values)
        end

        define_singleton_method(:parse) do |input|
          data = Tama::Model.hash(input)
          values = fields.to_h do |field|
            value = data.key?(field.to_s) ? data[field.to_s] : data[field]
            value = transforms.fetch(field).call(value) if !value.nil? && transforms.key?(field)
            [field, value.nil? ? defaults.fetch(field, nil) : value]
          end

          new(**values)
        rescue Tama::Error::ParseError
          raise
        rescue Tama::Error => e
          raise Tama::Error::ParseError, "Invalid #{name || "model"}: #{e.message}"
        rescue => e
          raise Tama::Error::ParseError, "Invalid #{name || "model"}: #{e.message}"
        end
      end
    end

    def hash(input)
      input = JSON.parse(input) if input.is_a?(String)
      raise Tama::Error::ParseError, "Expected a JSON object" unless input.is_a?(Hash)

      input
    rescue JSON::ParserError => e
      raise Tama::Error::ParseError, "Malformed JSON: #{e.message}"
    end

    def validate!(values, required:, types:, name:)
      missing = required.select { |field| blank?(values[field]) }
      unless missing.empty?
        raise Tama::Error::ValidationError.new("Missing required fields: #{missing.join(", ")}", errors: {required: missing})
      end

      types.each do |field, expected|
        value = values[field]
        next if value.nil? || valid_type?(value, expected)

        raise Tama::Error::ValidationError.new(
          "#{field} has an invalid type for #{name || "model"}",
          errors: {field => "must be #{type_name(expected)}"}
        )
      end
    end

    def blank?(value)
      value.nil? || (value.is_a?(String) && value.empty?)
    end

    def valid_type?(value, expected)
      Array(expected).any? { |type| value.is_a?(type) }
    end

    def type_name(expected)
      Array(expected).join(" or ")
    end
  end
end
