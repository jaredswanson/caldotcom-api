# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mounted at /v2/slots. GET /v2/slots has no response schema (§5 rule 3),
    # so `list` returns whatever the connection hands back, raw.
    class Slots < Base
      def list(**params)
        raw(get_json(scope, params, api_version: ApiVersion::SLOTS))
      end

      def reservations
        SlotReservations.new(connection, scope / 'reservations')
      end
    end
  end
end
