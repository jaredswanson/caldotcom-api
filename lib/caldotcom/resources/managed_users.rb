# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mounted under /v2/oauth-clients/{clientId}/users. One of the 13
    # operations requiring client_secret — see Resources::OauthClients.
    class ManagedUsers < Base
      def list(**params)
        paginate(:limit_offset, scope, params, type: Types::ManagedUser)
      end

      def get(id)
        to_type(Types::ManagedUser, unwrap(get_json(scope / id)))
      end

      def create(**body)
        to_type(Types::ManagedUser, unwrap(post_json(scope, body)))
      end

      def update(id, **body)
        to_type(Types::ManagedUser, unwrap(patch_json(scope / id, body)))
      end

      def delete(id)
        unwrap(delete_json(scope / id))
      end

      def force_refresh(user_id)
        to_type(Types::Tokens, unwrap(post_json(scope / user_id / "force-refresh", {})))
      end
    end
  end
end
