# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mounted at /v2/organizations/{orgId}/attributes/{attrId}/options
    class AttributeOptions < Base
      def list
        to_types(Types::AttributeOption, unwrap(get_json(scope)))
      end

      def create(**body)
        to_type(Types::AttributeOption, unwrap(post_json(scope, body)))
      end

      def update(id, **body)
        to_type(Types::AttributeOption, unwrap(patch_json(scope / id, body)))
      end

      def delete(id)
        unwrap(delete_json(scope / id))
      end

      def assigned
        to_types(Types::AttributeOption, unwrap(get_json(scope / "assigned")))
      end

      def assign(user_id, **body)
        unwrap(post_json(scope / "assign" / user_id, body))
      end

      def for_user(user_id)
        to_types(Types::AttributeOption, unwrap(get_json(scope / "assign" / user_id)))
      end

      def unassign(user_id, option_id)
        unwrap(delete_json(scope / "assign" / user_id / option_id))
      end

      def update_assignment(user_id, option_id, **body)
        unwrap(patch_json(scope / "assign" / user_id / option_id, body))
      end
    end
  end
end
