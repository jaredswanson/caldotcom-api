# frozen_string_literal: true

module Caldotcom
  module Types
    BusyTime = Data.define(:start, :end, :title, :source, :raw) do
      def self.from_h(hash)
        Support.build(self, hash)
      end
    end
  end
end
