# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mounted at /v2/insights. All ten operations return report/aggregate
    # payloads with no stable schema shape worth typing — plain hashes.
    class Insights < Base
      def booking_kpi_stats(**params)
        unwrap(get_json(scope / "booking-kpi-stats", params))
      end

      def booking_event_trends(**params)
        unwrap(get_json(scope / "booking-event-trends", params))
      end

      def booking_average_duration(**params)
        unwrap(get_json(scope / "booking-average-duration", params))
      end

      def booking_members(**params)
        unwrap(get_json(scope / "booking-members", params))
      end

      def routing_forms_by_status(**params)
        unwrap(get_json(scope / "routing-forms-by-status", params))
      end

      def routing_form_responses(**params)
        unwrap(get_json(scope / "routing-form-responses", params))
      end

      def routing_form_field_options(**params)
        unwrap(get_json(scope / "routing-form-field-options", params))
      end

      def routing_form_response_headers(**params)
        unwrap(get_json(scope / "routing-form-response-headers", params))
      end

      def routing_failed_bookings_by_field(**params)
        unwrap(get_json(scope / "routing-failed-bookings-by-field", params))
      end

      def routing_routed_to_per_period(**params)
        unwrap(get_json(scope / "routing-routed-to-per-period", params))
      end
    end
  end
end
