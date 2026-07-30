# frozen_string_literal: true

module Caldotcom
  module Types
    Credits = Data.define(:total_monthly_credits, :total_remaining_monthly_credits,
                           :additional_credits, :raw) do
      def self.from_h(hash)
        Support.build(self, hash)
      end
    end
  end
end
