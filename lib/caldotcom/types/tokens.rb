# frozen_string_literal: true

module Caldotcom
  module Types
    Tokens = Support.define(:access_token, :refresh_token, :access_token_expires_at, :refresh_token_expires_at)
  end
end
