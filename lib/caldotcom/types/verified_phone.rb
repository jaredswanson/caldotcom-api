# frozen_string_literal: true

module Caldotcom
  module Types
    VerifiedPhone = Support.define(:id, :phone_number, :user_id, :team_id)
  end
end
