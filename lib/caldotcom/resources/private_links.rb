# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mounted under /v2/event-types/{eventTypeId}/private-links
    class PrivateLinks < Base
      def list
        to_types(Types::PrivateLink, unwrap(get_json(scope)))
      end

      def create(**body)
        to_type(Types::PrivateLink, unwrap(post_json(scope, body)))
      end

      def update(link_id, **body)
        to_type(Types::PrivateLink, unwrap(patch_json(scope / link_id, body)))
      end

      def delete(link_id)
        unwrap(delete_json(scope / link_id))
      end
    end
  end
end
