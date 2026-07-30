# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mounted at /v2/oauth-clients. `users` and `webhooks` require
    # client_secret; per docs/design.md §6 this raises ConfigurationError
    # at accessor-construction time, not on first request.
    class OauthClients < Base
      def initialize(connection, scope, configuration:)
        super(connection, scope)
        @configuration = configuration
      end

      def list
        to_types(Types::OauthClient, unwrap(get_json(scope)))
      end

      def get(id)
        to_type(Types::OauthClient, unwrap(get_json(scope / id)))
      end

      def create(**body)
        to_type(Types::OauthClient, unwrap(post_json(scope, body)))
      end

      def update(id, **body)
        to_type(Types::OauthClient, unwrap(patch_json(scope / id, body)))
      end

      def delete(id)
        unwrap(delete_json(scope / id))
      end

      def users(client_id)
        require_client_secret!
        ManagedUsers.new(connection, scope / client_id / "users")
      end

      def webhooks(client_id)
        require_client_secret!
        Webhooks.new(connection, scope / client_id / "webhooks")
      end

      private

      def require_client_secret!
        return if @configuration.client_secret?

        raise ConfigurationError, "client_secret is required for oauth-client managed-user and webhook operations"
      end
    end
  end
end
