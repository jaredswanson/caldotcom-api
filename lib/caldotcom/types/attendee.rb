# frozen_string_literal: true

module Caldotcom
  module Types
    Attendee = Support.define(:name, :email, :timezone, :phone_number, :language)
  end
end
