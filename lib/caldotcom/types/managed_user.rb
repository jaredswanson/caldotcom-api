# frozen_string_literal: true

module Caldotcom
  module Types
    ManagedUser = Data.define(:id, :email, :username, :name, :timezone, :raw) do
      def self.from_h(hash)
        Support.build(self, hash)
      end
    end
  end
end
