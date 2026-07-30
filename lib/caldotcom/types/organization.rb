# frozen_string_literal: true

module Caldotcom
  module Types
    Organization = Data.define(:id, :name, :slug, :logo_url, :bio, :raw) do
      def self.from_h(hash)
        Support.build(self, hash)
      end
    end
  end
end
