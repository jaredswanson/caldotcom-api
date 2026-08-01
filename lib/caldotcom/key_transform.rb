# frozen_string_literal: true

module Caldotcom
  # Converts snake_case hash keys to camelCase, recursively, for outgoing
  # request bodies and query params. The Cal.com API is camelCase
  # throughout; this lets resource methods accept idiomatic Ruby kwargs
  # like `event_type_id:` and have them cross the wire correctly. Keys
  # that are already camelCase (or contain no underscores) pass through
  # untouched. Knows nothing about HTTP, Faraday, or resources.
  module KeyTransform
    module_function

    # @param value [Hash, Array, Object] a request body or query params hash
    # @return [Hash, Array, Object] the same structure with every Hash key
    #   camelised, recursing into nested Hashes and Arrays
    def camelize(value)
      return camelize_hash(value) if value.is_a?(Hash)
      return value.map { |v| camelize(v) } if value.is_a?(Array)

      value
    end

    def camelize_hash(hash)
      hash.each_with_object({}) { |(k, v), h| h[camelize_key(k)] = camelize(v) }
    end

    def camelize_key(key)
      string = key.to_s
      return string unless string.include?('_')

      head, *rest = string.split('_')
      (head + rest.map(&:capitalize).join).to_s
    end
  end
end
