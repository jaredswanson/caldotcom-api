# frozen_string_literal: true

module Caldotcom
  module Types
    PrivateLink = Data.define(:link_id, :booking_url, :expires_at, :max_usage_count, :usage_count, :raw) do
      def self.from_h(hash)
        Support.build(self, hash)
      end
    end
  end
end
