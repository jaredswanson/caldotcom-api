# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mounted at /v2/notifications
    class Notifications < Base
      def subscribe_app_push(**body)
        unwrap(post_json(scope / "app-push" / "subscribe", body))
      end

      def unsubscribe_app_push(**body)
        unwrap(post_json(scope / "app-push" / "unsubscribe", body))
      end
    end
  end
end
