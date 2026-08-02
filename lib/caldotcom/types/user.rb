# frozen_string_literal: true

module Caldotcom
  module Types
    User = Support.define(:id, :username, :name, :email, :timezone, :avatar_url, :role)
  end
end
