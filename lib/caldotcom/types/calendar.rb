# frozen_string_literal: true

module Caldotcom
  module Types
    Calendar = Support.define(:credential_id, :type, :integration, :primary, :name, :external_id)
  end
end
