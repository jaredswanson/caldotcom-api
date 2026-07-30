# frozen_string_literal: true

module Caldotcom
  module Types
    EventType = Data.define(:id, :title, :slug, :length_in_minutes, :description,
                             :locations, :hosts, :schedule_id, :hidden, :raw) do
      def self.from_h(hash)
        Support.build(self, hash)
      end
    end
  end
end
