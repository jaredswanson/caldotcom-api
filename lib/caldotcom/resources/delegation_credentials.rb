# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mounted under /organizations/{orgId}/delegation-credentials
    class DelegationCredentials < Base
      def list
        to_types(Types::DelegationCredential, unwrap(get_json(scope)))
      end

      def get(id)
        to_type(Types::DelegationCredential, unwrap(get_json(scope / id)))
      end

      def create(**body)
        to_type(Types::DelegationCredential, unwrap(post_json(scope, body)))
      end

      def update(id, **body)
        to_type(Types::DelegationCredential, unwrap(patch_json(scope / id, body)))
      end

      def delete(id)
        unwrap(delete_json(scope / id))
      end

      def reset_rotation(id)
        unwrap(post_json(scope / id / 'reset-rotation', {}))
      end
    end
  end
end
