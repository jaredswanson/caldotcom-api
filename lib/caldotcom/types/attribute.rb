# frozen_string_literal: true

module Caldotcom
  module Types
    Attribute = Data.define(:id, :name, :slug, :type, :enabled, :options, :raw) do
      def self.from_h(hash)
        Support.build(self, hash)
      end
    end
  end
end
