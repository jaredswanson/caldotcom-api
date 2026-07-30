# frozen_string_literal: true

module Caldotcom
  module Types
    BookingHost = Data.define(:id, :name, :email, :username, :timezone, :raw) do
      def self.from_h(hash)
        Support.build(self, hash)
      end
    end
  end
end
