# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mounted under /v2/verified-resources/emails and
    # .../organizations/{id}/teams/{id}/verified-resources/emails etc.
    class VerifiedEmails < Base
      def list
        to_types(Types::VerifiedEmail, unwrap(get_json(scope)))
      end

      def get(id)
        to_type(Types::VerifiedEmail, unwrap(get_json(scope / id)))
      end

      def request_code(**body)
        unwrap(post_json(scope / "verify-code" / "request", body))
      end

      def verify(**body)
        to_type(Types::VerifiedEmail, unwrap(post_json(scope / "verify-code", body)))
      end
    end
  end
end
