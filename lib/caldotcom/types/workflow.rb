# frozen_string_literal: true

module Caldotcom
  module Types
    Workflow = Data.define(:id, :name, :trigger, :steps, :active_on, :raw) do
      def self.from_h(hash)
        Support.build(self, hash)
      end
    end
  end
end
