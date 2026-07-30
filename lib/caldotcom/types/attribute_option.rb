# frozen_string_literal: true

module Caldotcom
  module Types
    AttributeOption = Data.define(:id, :attribute_id, :value, :slug, :raw) do
      def self.from_h(hash)
        Support.build(self, hash)
      end
    end
  end
end
