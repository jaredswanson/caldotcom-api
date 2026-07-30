# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mounted under /v2/bookings/{uid}/attendees
    class Attendees < Base
      def list
        to_types(Types::Attendee, unwrap(get_json(scope)))
      end

      def get(id)
        to_type(Types::Attendee, unwrap(get_json(scope / id)))
      end

      def create(**body)
        to_type(Types::Attendee, unwrap(post_json(scope, body)))
      end
    end
  end
end
