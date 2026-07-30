# frozen_string_literal: true

module Caldotcom
  module Types
    Slot = Data.define(:start, :end, :attendees, :raw) do
      def self.from_h(hash)
        Support.build(self, hash)
      end
    end
  end
end
