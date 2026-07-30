# frozen_string_literal: true

module Caldotcom
  module Resources
    # GET/PATCH/DELETE /v2/me/booking-limits
    class BookingLimits < Base
      def get
        unwrap(get_json(scope))
      end

      def update(**body)
        unwrap(patch_json(scope, body))
      end

      def clear
        unwrap(delete_json(scope))
      end
    end
  end
end
