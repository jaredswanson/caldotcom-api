# frozen_string_literal: true

module Caldotcom
  module Types
    SlotReservation = Support.define(:uid, :slot_id, :event_type_id, :expires_at)
  end
end
