# frozen_string_literal: true

module Caldotcom
  module Types
    Membership = Data.define(:id, :user_id, :team_id, :role, :accepted, :raw) do
      def self.from_h(hash)
        Support.build(self, hash)
      end
    end
  end
end
