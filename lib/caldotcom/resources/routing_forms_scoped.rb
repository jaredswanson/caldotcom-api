# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mounted under /organizations/{orgId}/routing-forms,
    # /organizations/{orgId}/teams/{teamId}/routing-forms.
    class RoutingFormsScoped < Base
      def list(**params)
        paginate(:take_skip, scope, params, type: Types::RoutingForm)
      end

      def responses(form_id)
        RoutingFormResponses.new(connection, scope / form_id / 'responses')
      end
    end
  end
end
