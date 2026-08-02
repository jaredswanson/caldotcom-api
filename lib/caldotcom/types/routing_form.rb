# frozen_string_literal: true

module Caldotcom
  module Types
    RoutingForm = Support.define(:id, :name, :description, :disabled, :fields, :routes)
  end
end
