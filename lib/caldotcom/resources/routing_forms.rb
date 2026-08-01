# frozen_string_literal: true

module Caldotcom
  module Resources
    # Root routing-forms accessor — /v2/routing-forms/{routingFormId}/slots
    class RoutingForms < Base
      def calculate_slots(routing_form_id, **params)
        raw(get_json(scope / routing_form_id / 'slots', params))
      end
    end
  end
end
