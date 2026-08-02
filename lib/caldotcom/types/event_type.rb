# frozen_string_literal: true

module Caldotcom
  module Types
    EventType = Support.define(:id, :title, :slug, :length_in_minutes, :description,
                               :locations, :hosts, :schedule_id, :hidden)
  end
end
