# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mounted at /v2/selected-calendars
    class SelectedCalendars < Base
      def create(**body)
        unwrap(post_json(scope, body))
      end

      def delete(**params)
        unwrap(delete_json(scope, params))
      end
    end
  end
end
