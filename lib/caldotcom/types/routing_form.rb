# frozen_string_literal: true

module Caldotcom
  module Types
    RoutingForm = Data.define(:id, :name, :description, :disabled, :fields, :routes, :raw) do
      def self.from_h(hash)
        Support.build(self, hash)
      end
    end
  end
end
