# frozen_string_literal: true

module Caldotcom
  module Types
    User = Data.define(:id, :username, :name, :email, :timezone, :avatar_url, :role, :raw) do
      def self.from_h(hash)
        Support.build(self, hash)
      end
    end
  end
end
