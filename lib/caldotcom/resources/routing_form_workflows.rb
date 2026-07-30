# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mounted under /organizations/{orgId}/teams/{teamId}/workflows/routing-form
    class RoutingFormWorkflows < Base
      def list
        to_types(Types::Workflow, unwrap(get_json(scope)))
      end
    end
  end
end
