# frozen_string_literal: true

module Caldotcom
  module Types
    Workflow = Support.define(:id, :name, :trigger, :steps, :active_on)
  end
end
