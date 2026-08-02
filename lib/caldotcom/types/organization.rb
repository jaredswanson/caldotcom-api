# frozen_string_literal: true

module Caldotcom
  module Types
    Organization = Support.define(:id, :name, :slug, :logo_url, :bio)
  end
end
