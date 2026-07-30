# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mounted at /v2/api-keys
    class ApiKeys < Base
      def refresh(**body)
        unwrap(post_json(scope / "refresh", body))
      end
    end
  end
end
