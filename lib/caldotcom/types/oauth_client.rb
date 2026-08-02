# frozen_string_literal: true

module Caldotcom
  module Types
    OauthClient = Support.define(:id, :name, :secret, :permissions, :logo, :redirect_uris)
  end
end
