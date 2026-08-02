# frozen_string_literal: true

module Caldotcom
  module Types
    RoutingFormResponse = Support.define(:id, :form_id, :response, :routed_to_booking_uid)
  end
end
