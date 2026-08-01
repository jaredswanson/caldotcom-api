# frozen_string_literal: true

module Caldotcom
  module Resources
    # Reduced booking surface exposed under team/org/user scopes. The
    # scoped mounts do not offer cancel/confirm/reschedule — reusing
    # Resources::Bookings wholesale would expose methods that 404, so this
    # is a separate class. See docs/design.md §2.
    class ScopedBookings < Base
      def list(**params)
        paginate(:limit_cursor, scope, params, type: Types::Booking, api_version: ApiVersion::BOOKINGS_V2)
      end

      # Team scope only.
      def references(booking_uid)
        unwrap(get_json(scope / booking_uid / 'references'))
      end

      # Org scope only.
      def report(**body)
        unwrap(post_json(scope / 'report', body))
      end

      # Org scope only.
      def block(**body)
        unwrap(post_json(scope / 'block', body))
      end
    end
  end
end
