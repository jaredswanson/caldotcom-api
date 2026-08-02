# frozen_string_literal: true

module Caldotcom
  module Types
    ManagedUser = Support.define(:id, :email, :username, :name, :timezone)
  end
end
