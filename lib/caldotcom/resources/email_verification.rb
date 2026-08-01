# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mounted under /v2/bookings/verification/email
    class EmailVerification < Base
      def send_code(**body)
        unwrap(post_json(scope / 'send-code', body))
      end

      def check(**params)
        raw(get_json(scope / 'check', params))
      end

      def verify_code(**body)
        unwrap(post_json(scope / 'verify-code', body))
      end
    end
  end
end
