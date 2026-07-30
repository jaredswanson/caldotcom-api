# frozen_string_literal: true

module Caldotcom
  module Resources
    # GET/PATCH /v2/me
    class Me < Base
      def get
        to_type(Types::User, unwrap(get_json(scope)))
      end

      def update(**body)
        to_type(Types::User, unwrap(patch_json(scope, body)))
      end

      def booking_limits
        BookingLimits.new(connection, scope / "booking-limits")
      end

      def ooo
        Ooo.new(connection, scope / "out-of-office")
      end
    end
  end
end
