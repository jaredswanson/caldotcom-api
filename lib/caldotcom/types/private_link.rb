# frozen_string_literal: true

module Caldotcom
  module Types
    PrivateLink = Support.define(:link_id, :booking_url, :expires_at, :max_usage_count, :usage_count)
  end
end
