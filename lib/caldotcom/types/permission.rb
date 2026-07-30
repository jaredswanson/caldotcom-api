# frozen_string_literal: true

module Caldotcom
  module Types
    Permission = Data.define(:id, :resource, :action, :raw) do
      def self.from_h(hash)
        Support.build(self, hash)
      end
    end
  end
end
