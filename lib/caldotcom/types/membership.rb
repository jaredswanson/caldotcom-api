# frozen_string_literal: true

module Caldotcom
  module Types
    Membership = Support.define(:id, :user_id, :team_id, :role, :accepted)
  end
end
