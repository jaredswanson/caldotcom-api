# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mounted under /organizations/{orgId}/roles,
    # /organizations/{orgId}/teams/{teamId}/roles.
    class Roles < Base
      def list(**params)
        paginate(:take_skip, scope, params, type: Types::OrganizationRole)
      end

      def get(id)
        to_type(Types::OrganizationRole, unwrap(get_json(scope / id)))
      end

      def create(**body)
        to_type(Types::OrganizationRole, unwrap(post_json(scope, body)))
      end

      def update(id, **body)
        to_type(Types::OrganizationRole, unwrap(patch_json(scope / id, body)))
      end

      def delete(id)
        unwrap(delete_json(scope / id))
      end

      def permissions(role_id)
        Permissions.new(connection, scope / role_id / 'permissions')
      end
    end
  end
end
