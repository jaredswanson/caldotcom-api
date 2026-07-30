# frozen_string_literal: true

module Caldotcom
  module Types
    Calendar = Data.define(:credential_id, :type, :integration, :primary, :name, :external_id, :raw) do
      def self.from_h(hash)
        Support.build(self, hash)
      end
    end
  end
end
