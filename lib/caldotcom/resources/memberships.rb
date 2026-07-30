# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mounted under /teams/{teamId}/memberships,
    # /organizations/{orgId}/memberships,
    # /organizations/{orgId}/teams/{teamId}/memberships.
    class Memberships < Base
      def list(**params)
        paginate(:take_skip, scope, params, type: Types::Membership)
      end

      def get(id)
        to_type(Types::Membership, unwrap(get_json(scope / id)))
      end

      def create(**body)
        to_type(Types::Membership, unwrap(post_json(scope, body)))
      end

      def update(id, **body)
        to_type(Types::Membership, unwrap(patch_json(scope / id, body)))
      end

      def delete(id)
        unwrap(delete_json(scope / id))
      end
    end
  end
end
