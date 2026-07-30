# frozen_string_literal: true

module Caldotcom
  module Types
    Location = Data.define(:type, :address, :link, :phone, :raw) do
      def self.from_h(hash)
        Support.build(self, hash)
      end
    end
  end
end
