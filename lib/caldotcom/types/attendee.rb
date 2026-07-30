# frozen_string_literal: true

module Caldotcom
  module Types
    Attendee = Data.define(:name, :email, :timezone, :phone_number, :language, :raw) do
      def self.from_h(hash)
        Support.build(self, hash)
      end
    end
  end
end
