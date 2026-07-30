# frozen_string_literal: true

module Caldotcom
  module Types
    OooEntry = Data.define(:id, :start, :end, :reason, :to_user_id, :raw) do
      def self.from_h(hash)
        Support.build(self, hash)
      end
    end
  end
end
