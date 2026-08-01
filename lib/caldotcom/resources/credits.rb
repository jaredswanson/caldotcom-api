# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mounted at /v2/credits. GET /credits/available has no response
    # schema (§5 rule 3) — returned raw.
    class Credits < Base
      def available
        raw(get_json(scope / 'available'))
      end

      def charge(**body)
        to_type(Types::Credits, unwrap(post_json(scope / 'charge', body)))
      end
    end
  end
end
