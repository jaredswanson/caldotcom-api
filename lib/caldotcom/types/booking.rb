# frozen_string_literal: true

module Caldotcom
  module Types
    # One loose type for all booking variants (single, recurring, seated,
    # recurring+seated) — the spec's oneOf has no discriminator field, so
    # this models the fields common to all variants and leaves the rest
    # reachable via #raw. See docs/design.md §4.
    Booking = Data.define(:uid, :id, :title, :status, :start, :end, :duration,
                           :event_type_id, :attendees, :hosts, :location,
                           :meeting_url, :absent, :api_version, :raw) do
      def self.from_h(hash, api_version: nil)
        hash ||= {}
        built = Support.build(self, hash, api_version: api_version)
        attendees = Array(hash[:attendees]).map { |a| Attendee.from_h(a) }
        hosts = Array(hash[:hosts]).map { |h| BookingHost.from_h(h) }
        built.with(attendees: attendees, hosts: hosts)
      end

      def recurring?
        raw.key?(:recurringEventId) || raw.key?(:recurringBookingUid)
      end

      def seated?
        raw.key?(:seatUid) || raw.key?(:seatsPerTimeSlot)
      end
    end
  end
end
