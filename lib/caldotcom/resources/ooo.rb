# frozen_string_literal: true

module Caldotcom
  module Resources
    # Out-of-office entries. Mounted under /me, /teams/{id}/users/{id}, and
    # /organizations/{orgId}/users/{userId}.
    class Ooo < Base
      def list(**params)
        paginate(:take_skip, scope, params, type: Types::OooEntry)
      end

      def create(**body)
        to_type(Types::OooEntry, unwrap(post_json(scope, body)))
      end

      def update(id, **body)
        to_type(Types::OooEntry, unwrap(patch_json(scope / id, body)))
      end

      def delete(id)
        unwrap(delete_json(scope / id))
      end
    end
  end
end
