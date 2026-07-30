# frozen_string_literal: true

module Caldotcom
  module Types
    Team = Data.define(:id, :name, :slug, :parent_id, :logo_url, :bio, :is_organization, :raw) do
      def self.from_h(hash)
        Support.build(self, hash)
      end
    end
  end
end
