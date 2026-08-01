# frozen_string_literal: true

module Caldotcom
  module Resources
    # Managed-user token refresh — /v2/oauth/{clientId}/refresh. Requires
    # client_secret; raises ConfigurationError at construction if missing.
    class Oauth < Base
      def initialize(connection, scope, configuration:)
        super(connection, scope)
        return if configuration.client_secret?

        raise ConfigurationError,
              'client_secret is required for Caldotcom::Resources::Oauth'
      end

      def refresh(client_id, **body)
        to_type(Types::Tokens, unwrap(post_json(scope / client_id / 'refresh', body)))
      end
    end
  end
end
