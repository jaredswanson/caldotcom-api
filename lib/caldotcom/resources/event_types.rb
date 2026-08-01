# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mounted under /v2/event-types, /v2/teams/{id}/event-types,
    # /v2/organizations/{orgId}/teams/{teamId}/event-types.
    class EventTypes < Base
      def list(**params)
        paginate(:take_skip, scope, params, type: Types::EventType)
      end

      def get(id)
        to_type(Types::EventType, unwrap(get_json(scope / id)))
      end

      def create(**body)
        to_type(Types::EventType, unwrap(post_json(scope, body, api_version: ApiVersion::EVENT_TYPES_WRITE)))
      end

      def update(id, **body)
        to_type(Types::EventType, unwrap(patch_json(scope / id, body, api_version: ApiVersion::EVENT_TYPES_WRITE)))
      end

      def delete(id)
        unwrap(delete_json(scope / id))
      end

      def history(id)
        paginate(:limit_cursor, scope / id / 'history', {})
      end

      def scheduling_config(id)
        unwrap(get_json(scope / id / 'scheduling-config'))
      end

      def crm_sync_errors(id)
        paginate(:limit_cursor, scope / id / 'crm-sync-errors', {})
      end

      def webhooks(event_type_id)
        Webhooks.new(connection, scope / event_type_id / 'webhooks')
      end

      def private_links(event_type_id)
        PrivateLinks.new(connection, scope / event_type_id / 'private-links')
      end
    end
  end
end
