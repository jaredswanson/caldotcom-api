# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mounted under /v2/schedules, /v2/organizations/{orgId}/users/{userId}/schedules,
    # /v2/teams/{teamId}/schedules.
    class Schedules < Base
      def list(**params)
        paginate(:take_skip, scope, params, type: Types::Schedule)
      end

      def get(id)
        to_type(Types::Schedule, unwrap(get_json(scope / id, api_version: ApiVersion::SCHEDULES)))
      end

      def create(**body)
        to_type(Types::Schedule, unwrap(post_json(scope, body, api_version: ApiVersion::SCHEDULES)))
      end

      def update(id, **body)
        to_type(Types::Schedule, unwrap(patch_json(scope / id, body, api_version: ApiVersion::SCHEDULES)))
      end

      def delete(id)
        unwrap(delete_json(scope / id, api_version: ApiVersion::SCHEDULES))
      end

      def default
        to_type(Types::Schedule, unwrap(get_json(scope / 'default', api_version: ApiVersion::SCHEDULES)))
      end
    end
  end
end
