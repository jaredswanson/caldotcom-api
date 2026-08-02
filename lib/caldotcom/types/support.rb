# frozen_string_literal: true

module Caldotcom
  module Types
    # Shared helper used by every Types::* `.from_h`. Converts the API's
    # camelCase keys to the snake_case symbols each Data.define type
    # exposes as typed attributes, while leaving `#raw` holding the
    # untouched, wire-shaped hash.
    module Support
      module_function

      # Role mixed into Data.define(...) classes to provide `.from_h`.
      module FromH
        def from_h(hash, **extra)
          Support.build(self, hash, extra)
        end
      end

      # Builds a Data.define(...) type with a trailing :raw member and a
      # `.from_h` that delegates through Support.build.
      #
      # @param members [Array<Symbol>] the type's typed attributes (excluding :raw)
      # @return [Class] a Data.define(...) class extended with FromH
      def define(*members)
        Data.define(*members, :raw).tap { |klass| klass.extend(FromH) }
      end

      # @param klass [Class] a Data.define(...) type, whose members include :raw
      # @param hash [Hash] the raw (symbol-keyed, camelCase) API hash
      # @param extra [Hash] additional attributes to merge in (e.g. api_version)
      # @return [Object] an instance of klass
      def build(klass, hash, extra = {})
        hash ||= {}
        normalized = normalize(hash)
        values = select_attrs(klass, normalized)
        klass.new(**values, **extra, raw: hash)
      end

      def normalize(hash)
        hash.each_with_object({}) { |(key, value), memo| memo[underscore(key).to_sym] = value }
      end

      def select_attrs(klass, normalized)
        (klass.members - %i[raw]).to_h { |attr| [attr, normalized[attr]] }
      end

      def underscore(key)
        key.to_s.gsub(/([a-z\d])([A-Z])/, '\1_\2').downcase
      end
    end
  end
end
