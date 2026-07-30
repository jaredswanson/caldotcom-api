# frozen_string_literal: true

module Caldotcom
  module Types
    Webhook = Data.define(:id, :subscriber_url, :active, :event_triggers, :payload_template, :raw) do
      def self.from_h(hash)
        Support.build(self, hash)
      end
    end
  end
end
