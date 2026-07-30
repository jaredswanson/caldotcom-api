# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mounted under /v2/calendars/ics-feed
    class IcsFeed < Base
      def save(**body)
        raw(post_json(scope / "save", body))
      end

      def check(**params)
        raw(get_json(scope / "check", params))
      end
    end
  end
end
