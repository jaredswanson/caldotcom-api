# frozen_string_literal: true

module Caldotcom
  module Types
    Tokens = Data.define(:access_token, :refresh_token, :access_token_expires_at, :refresh_token_expires_at, :raw) do
      def self.from_h(hash)
        Support.build(self, hash)
      end
    end
  end
end
