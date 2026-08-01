# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mount point for the 4 sub-resources hanging off a single user id
    # within an org or team — /v2/organizations/{orgId}/users/{userId}/...
    # and /v2/teams/{teamId}/users/{userId}/...
    class UserScope < Base
      def bookings
        ScopedBookings.new(connection, scope / 'bookings')
      end

      def conferencing
        Conferencing.new(connection, scope / 'conferencing')
      end

      def ooo
        Ooo.new(connection, scope / 'ooo')
      end

      def schedules
        Schedules.new(connection, scope / 'schedules')
      end
    end
  end
end
