# frozen_string_literal: true

module Caldotcom
  module Types
    SlotReservation = Data.define(:uid, :slot_id, :event_type_id, :expires_at, :raw) do
      def self.from_h(hash)
        Support.build(self, hash)
      end
    end
  end
end
