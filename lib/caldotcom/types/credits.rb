# frozen_string_literal: true

module Caldotcom
  module Types
    Credits = Support.define(:total_monthly_credits, :total_remaining_monthly_credits,
                             :additional_credits)
  end
end
