# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mounted under /organizations/{orgId}/teams/{teamId}/workflows
    class Workflows < Base
      def list(**params)
        paginate(:take_skip, scope, params, type: Types::Workflow)
      end

      def get(id)
        to_type(Types::Workflow, unwrap(get_json(scope / id)))
      end

      def create(**body)
        to_type(Types::Workflow, unwrap(post_json(scope, body)))
      end

      def update(id, **body)
        to_type(Types::Workflow, unwrap(patch_json(scope / id, body)))
      end

      def delete(id)
        unwrap(delete_json(scope / id))
      end

      def routing_form
        RoutingFormWorkflows.new(connection, scope / "routing-form")
      end
    end
  end
end
