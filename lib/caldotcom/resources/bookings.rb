# frozen_string_literal: true

module Caldotcom
  module Resources
    # Root booking surface — GET /v2/bookings and the full member action set.
    # The scoped mounts (team/org) get the reduced Resources::ScopedBookings.
    class Bookings < Base
      def list(**params)
        paginate(:limit_cursor, scope, params, type: Types::Booking, api_version: ApiVersion::BOOKINGS_LIST)
      end

      def get(uid)
        to_type(Types::Booking, unwrap(get_json(scope / uid, api_version: ApiVersion::BOOKINGS_V2)))
      end

      def create(**body)
        to_type(Types::Booking, unwrap(post_json(scope, body, api_version: ApiVersion::BOOKINGS_V2)))
      end

      def by_seat(seat_uid)
        to_type(Types::Booking, unwrap(get_json(scope / "seat" / seat_uid, api_version: ApiVersion::BOOKINGS_V2)))
      end

      def reschedule(uid, **body)
        to_type(Types::Booking, unwrap(post_json(scope / uid / "reschedule", body, api_version: ApiVersion::BOOKINGS_V2)))
      end

      def request_reschedule(uid, **body)
        unwrap(post_json(scope / uid / "request-reschedule", body, api_version: ApiVersion::BOOKINGS_V2))
      end

      def cancel(uid, **body)
        unwrap(post_json(scope / uid / "cancel", body, api_version: ApiVersion::BOOKINGS_V2))
      end

      def confirm(uid, **body)
        to_type(Types::Booking, unwrap(post_json(scope / uid / "confirm", body, api_version: ApiVersion::BOOKINGS_V2)))
      end

      def decline(uid, **body)
        to_type(Types::Booking, unwrap(post_json(scope / uid / "decline", body, api_version: ApiVersion::BOOKINGS_V2)))
      end

      def mark_absent(uid, **body)
        unwrap(post_json(scope / uid / "mark-absent", body, api_version: ApiVersion::BOOKINGS_V2))
      end

      def reassign(uid, user_id = nil, **body)
        path = user_id ? scope / uid / "reassign" / user_id : scope / uid / "reassign"
        to_type(Types::Booking, unwrap(post_json(path, body, api_version: ApiVersion::BOOKINGS_V2)))
      end

      def update_location(uid, **body)
        to_type(Types::Booking, unwrap(patch_json(scope / uid / "location", body, api_version: ApiVersion::BOOKINGS_V2)))
      end

      def recordings(uid)
        unwrap(get_json(scope / uid / "recordings", api_version: ApiVersion::BOOKINGS_V2))
      end

      def transcripts(uid)
        unwrap(get_json(scope / uid / "transcripts", api_version: ApiVersion::BOOKINGS_V2))
      end

      def calendar_links(uid)
        unwrap(get_json(scope / uid / "calendar-links", api_version: ApiVersion::BOOKINGS_V2))
      end

      def references(uid)
        unwrap(get_json(scope / uid / "references", api_version: ApiVersion::BOOKINGS_V2))
      end

      def conferencing_sessions(uid)
        unwrap(get_json(scope / uid / "conferencing-sessions", api_version: ApiVersion::BOOKINGS_V2))
      end

      def routing_trace(uid)
        unwrap(get_json(scope / uid / "routing-trace", api_version: ApiVersion::BOOKINGS_V2))
      end

      def attendees(uid)
        Attendees.new(connection, scope / uid / "attendees")
      end

      def add_guests(uid, **body)
        unwrap(post_json(scope / uid / "guests", body, api_version: ApiVersion::BOOKINGS_LEGACY))
      end

      def verification
        EmailVerification.new(connection, scope / "verification" / "email")
      end
    end
  end
end
