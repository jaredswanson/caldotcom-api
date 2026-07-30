# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mounted at /v2/destination-calendars
    class DestinationCalendars < Base
      def replace(**body)
        unwrap(put_json(scope, body))
      end
    end
  end
end
