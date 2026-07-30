# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mounted under /routing-forms/{formId}/responses
    class RoutingFormResponses < Base
      def list(**params)
        paginate(:take_skip, scope, params, type: Types::RoutingFormResponse)
      end

      def create(**body)
        to_type(Types::RoutingFormResponse, unwrap(post_json(scope, body)))
      end

      def update(id, **body)
        to_type(Types::RoutingFormResponse, unwrap(patch_json(scope / id, body)))
      end
    end
  end
end
