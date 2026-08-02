# frozen_string_literal: true

module Caldotcom
  module Types
    Team = Support.define(:id, :name, :slug, :parent_id, :logo_url, :bio, :is_organization)
  end
end
