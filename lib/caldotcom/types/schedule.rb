# frozen_string_literal: true

module Caldotcom
  module Types
    Schedule = Data.define(:id, :name, :timezone, :is_default, :availability, :raw) do
      def self.from_h(hash)
        hash ||= {}
        built = Support.build(self, hash)
        availability = Array(hash[:availability]).map { |a| ScheduleAvailability.from_h(a) }
        built.with(availability: availability)
      end
    end
  end
end
