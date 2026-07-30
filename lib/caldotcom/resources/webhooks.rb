# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mounted under /v2/webhooks, /v2/event-types/{id}/webhooks,
    # /v2/oauth-clients/{id}/webhooks, /v2/organizations/{orgId}/webhooks.
    class Webhooks < Base
      def list(**params)
        paginate(:take_skip, scope, params, type: Types::Webhook)
      end

      def get(id)
        to_type(Types::Webhook, unwrap(get_json(scope / id)))
      end

      def create(**body)
        to_type(Types::Webhook, unwrap(post_json(scope, body)))
      end

      def update(id, **body)
        to_type(Types::Webhook, unwrap(patch_json(scope / id, body)))
      end

      def delete(id)
        unwrap(delete_json(scope / id))
      end

      def delete_all
        unwrap(delete_json(scope))
      end
    end
  end
end
