# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mounted under /v2/slots/reservations
    class SlotReservations < Base
      def create(**body)
        to_type(Types::SlotReservation, unwrap(post_json(scope, body, api_version: ApiVersion::SLOTS)))
      end

      def get(uid)
        to_type(Types::SlotReservation, unwrap(get_json(scope / uid, api_version: ApiVersion::SLOTS)))
      end

      def update(uid, **body)
        to_type(Types::SlotReservation, unwrap(patch_json(scope / uid, body, api_version: ApiVersion::SLOTS)))
      end

      def delete(uid)
        unwrap(delete_json(scope / uid, api_version: ApiVersion::SLOTS))
      end
    end
  end
end
