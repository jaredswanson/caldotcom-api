# frozen_string_literal: true

module Caldotcom
  module Types
    DelegationCredential = Data.define(:id, :workspace_platform, :domain, :enabled, :raw) do
      def self.from_h(hash)
        Support.build(self, hash)
      end
    end
  end
end
