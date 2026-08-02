# frozen_string_literal: true

module Caldotcom
  module Types
    Attribute = Support.define(:id, :name, :slug, :type, :enabled, :options)
  end
end
