# frozen_string_literal: true

module Caldotcom
  module Types
    VerifiedPhone = Data.define(:id, :phone_number, :user_id, :team_id, :raw) do
      def self.from_h(hash)
        Support.build(self, hash)
      end
    end
  end
end
