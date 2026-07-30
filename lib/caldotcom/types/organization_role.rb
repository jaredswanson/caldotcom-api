# frozen_string_literal: true

module Caldotcom
  module Types
    OrganizationRole = Data.define(:id, :name, :color, :description, :team_id, :raw) do
      def self.from_h(hash)
        Support.build(self, hash)
      end
    end
  end
end
