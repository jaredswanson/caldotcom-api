# frozen_string_literal: true

module Caldotcom
  module Types
    ConferencingApp = Data.define(:id, :type, :app_slug, :default, :raw) do
      def self.from_h(hash)
        Support.build(self, hash)
      end
    end
  end
end
