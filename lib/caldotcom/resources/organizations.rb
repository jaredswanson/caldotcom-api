# frozen_string_literal: true

module Caldotcom
  module Resources
    # Managed-organization collection only — mounted at
    # /v2/organizations/{orgId}/organizations. There is no root
    # GET/POST /v2/organizations (verified against the spec; see
    # docs/design.md §1).
    class Organizations < Base
      def list(**params)
        paginate(:take_skip, scope, params, type: Types::Organization)
      end

      def create(**body)
        to_type(Types::Organization, unwrap(post_json(scope, body)))
      end

      def get(id)
        to_type(Types::Organization, unwrap(get_json(scope / id)))
      end

      def update(id, **body)
        to_type(Types::Organization, unwrap(patch_json(scope / id, body)))
      end

      def delete(id)
        unwrap(delete_json(scope / id))
      end
    end
  end
end
