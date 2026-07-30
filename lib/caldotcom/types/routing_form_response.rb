# frozen_string_literal: true

module Caldotcom
  module Types
    RoutingFormResponse = Data.define(:id, :form_id, :response, :routed_to_booking_uid, :raw) do
      def self.from_h(hash)
        Support.build(self, hash)
      end
    end
  end
end
