# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mounted at /v2/organizations/{orgId}/attributes
    class Attributes < Base
      def list(**params)
        paginate(:take_skip, scope, params, type: Types::Attribute)
      end

      def get(id)
        to_type(Types::Attribute, unwrap(get_json(scope / id)))
      end

      def create(**body)
        to_type(Types::Attribute, unwrap(post_json(scope, body)))
      end

      def update(id, **body)
        to_type(Types::Attribute, unwrap(patch_json(scope / id, body)))
      end

      def delete(id)
        unwrap(delete_json(scope / id))
      end

      def options(attr_id)
        AttributeOptions.new(connection, scope / attr_id / 'options')
      end

      def options_by_slug(slug)
        unwrap(get_json(scope / 'options' / slug))
      end

      def assignments(user_id, **params)
        paginate(:limit_cursor, scope / 'assignments' / user_id / 'history', params)
      end

      def sync_history(**params)
        paginate(:limit_cursor, scope / 'sync-history', params)
      end

      def sync_history_for(user_id, **params)
        paginate(:limit_cursor, scope / 'sync-history' / 'user' / user_id, params)
      end
    end
  end
end
