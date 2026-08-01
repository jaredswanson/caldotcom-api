# frozen_string_literal: true

module Caldotcom
  module Resources
    # Team collection. Mounted at /v2/teams and
    # /v2/organizations/{orgId}/teams. `mine` and `event_types` are only
    # meaningful (and only routed to) under an organization scope.
    class Teams < Base
      def list(**params)
        paginate(:take_skip, scope, params, type: Types::Team)
      end

      def create(**body)
        to_type(Types::Team, unwrap(post_json(scope, body)))
      end

      def get(id)
        to_type(Types::Team, unwrap(get_json(scope / id)))
      end

      def update(id, **body)
        to_type(Types::Team, unwrap(patch_json(scope / id, body)))
      end

      def delete(id)
        unwrap(delete_json(scope / id))
      end

      # Org-scope only: GET /organizations/{orgId}/teams/me
      def mine
        to_type(Types::Team, unwrap(get_json(scope / 'me')))
      end

      # Org-scope only: GET /organizations/{orgId}/teams/event-types
      def event_types
        EventTypes.new(connection, scope / 'event-types')
      end
    end
  end
end
