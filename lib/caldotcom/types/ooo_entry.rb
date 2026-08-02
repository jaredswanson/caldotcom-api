# frozen_string_literal: true

module Caldotcom
  module Types
    OooEntry = Support.define(:id, :start, :end, :reason, :to_user_id)
  end
end
