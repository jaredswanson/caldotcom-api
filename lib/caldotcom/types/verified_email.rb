# frozen_string_literal: true

module Caldotcom
  module Types
    VerifiedEmail = Support.define(:id, :email, :user_id, :team_id)
  end
end
