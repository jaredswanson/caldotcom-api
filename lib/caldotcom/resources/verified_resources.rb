# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mounted at /v2/verified-resources, /v2/teams/{id}/verified-resources,
    # /v2/organizations/{orgId}/teams/{teamId}/verified-resources.
    class VerifiedResources < Base
      def emails
        VerifiedEmails.new(connection, scope / "emails")
      end

      def phones
        VerifiedPhones.new(connection, scope / "phones")
      end
    end
  end
end
