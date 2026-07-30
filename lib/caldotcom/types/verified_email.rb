# frozen_string_literal: true

module Caldotcom
  module Types
    VerifiedEmail = Data.define(:id, :email, :user_id, :team_id, :raw) do
      def self.from_h(hash)
        Support.build(self, hash)
      end
    end
  end
end
