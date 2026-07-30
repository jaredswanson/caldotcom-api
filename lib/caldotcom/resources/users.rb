# frozen_string_literal: true

module Caldotcom
  module Resources
    # Org-scoped user collection — /v2/organizations/{orgId}/users
    class Users < Base
      def list(**params)
        paginate(:take_skip, scope, params, type: Types::User)
      end

      def create(**body)
        to_type(Types::User, unwrap(post_json(scope, body)))
      end

      def update(id, **body)
        to_type(Types::User, unwrap(patch_json(scope / id, body)))
      end

      def delete(id)
        unwrap(delete_json(scope / id))
      end
    end
  end
end
