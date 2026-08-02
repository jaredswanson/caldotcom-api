# frozen_string_literal: true

module Caldotcom
  module Types
    Webhook = Support.define(:id, :subscriber_url, :active, :event_triggers, :payload_template)
  end
end
