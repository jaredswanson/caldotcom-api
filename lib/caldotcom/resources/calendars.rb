# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mounted at /v2/calendars
    class Calendars < Base
      def list
        to_types(Types::Calendar, unwrap(get_json(scope)))
      end

      def busy_times(**params)
        to_types(Types::BusyTime, unwrap(get_json(scope / 'busy-times', params)))
      end

      def connect(calendar)
        raw(get_json(scope / calendar / 'connect'))
      end

      def save(calendar, **params)
        raw(get_json(scope / calendar / 'save', params))
      end

      def check(calendar)
        raw(get_json(scope / calendar / 'check'))
      end

      def credentials(calendar, **body)
        unwrap(post_json(scope / calendar / 'credentials', body))
      end

      def disconnect(calendar, **body)
        unwrap(post_json(scope / calendar / 'disconnect', body))
      end

      def ics_feed
        IcsFeed.new(connection, scope / 'ics-feed')
      end

      def event(calendar, uid)
        unwrap(get_json(scope / calendar / 'event' / uid))
      end

      def update_event(calendar, uid, **body)
        unwrap(patch_json(scope / calendar / 'event' / uid, body))
      end
    end
  end
end
