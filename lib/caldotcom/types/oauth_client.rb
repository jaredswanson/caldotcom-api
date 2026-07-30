# frozen_string_literal: true

module Caldotcom
  module Types
    OauthClient = Data.define(:id, :name, :secret, :permissions, :logo, :redirect_uris, :raw) do
      def self.from_h(hash)
        Support.build(self, hash)
      end
    end
  end
end
