# frozen_string_literal: true

module Caldotcom
  module Types
    DelegationCredential = Support.define(:id, :workspace_platform, :domain, :enabled)
  end
end
