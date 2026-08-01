# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mounted at /v2/stripe
    class Stripe < Base
      def connect
        raw(get_json(scope / 'connect'))
      end

      def save(**params)
        raw(get_json(scope / 'save', params))
      end

      def check
        raw(get_json(scope / 'check'))
      end
    end
  end
end
