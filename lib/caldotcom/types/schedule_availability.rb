# frozen_string_literal: true

module Caldotcom
  module Types
    ScheduleAvailability = Data.define(:days, :start_time, :end_time, :raw) do
      def self.from_h(hash)
        Support.build(self, hash)
      end
    end
  end
end
