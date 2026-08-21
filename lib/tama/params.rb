# frozen_string_literal: true

module Tama
  module Params
    module_function

    def hash(value, name)
      value = value.to_h if value.respond_to?(:to_h) && !value.is_a?(Hash)
      raise Error::ValidationError.new("#{name} must be a hash", errors: {name => "must be a hash"}) unless value.is_a?(Hash)

      value.transform_keys(&:to_s)
    end

    def require_string!(data, key)
      value = data[key]
      return value if value.is_a?(String) && !value.empty?

      raise Error::ValidationError.new("#{key} is required", errors: {key => "must be a non-empty string"})
    end

    def optional_string!(data, key)
      value = data[key]
      return if value.nil?
      return value if value.is_a?(String)

      raise Error::ValidationError.new("#{key} is invalid", errors: {key => "must be a string"})
    end
  end
end
