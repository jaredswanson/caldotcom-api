# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mount point for the ~12 sub-resources hanging off a single team id.
    # Constructed by `client.teams(id)` (root) and
    # `client.organizations(id).teams(id)` (org-scoped).
    class TeamScope < Base
      def get
        to_type(Types::Team, unwrap(get_json(scope)))
      end

      def update(**body)
        to_type(Types::Team, unwrap(patch_json(scope, body)))
      end

      def delete
        unwrap(delete_json(scope))
      end

      def invite(**body)
        unwrap(post_json(scope / "invite", body))
      end

      def bookings
        ScopedBookings.new(connection, scope / "bookings")
      end

      def event_types
        EventTypes.new(connection, scope / "event-types")
      end

      def memberships
        Memberships.new(connection, scope / "memberships")
      end

      def roles
        Roles.new(connection, scope / "roles")
      end

      def routing_forms
        RoutingFormsScoped.new(connection, scope / "routing-forms")
      end

      def schedules
        Schedules.new(connection, scope / "schedules")
      end

      def workflows
        Workflows.new(connection, scope / "workflows")
      end

      def verified_resources
        VerifiedResources.new(connection, scope / "verified-resources")
      end

      def conferencing
        Conferencing.new(connection, scope / "conferencing")
      end

      def stripe
        Stripe.new(connection, scope / "stripe")
      end

      def users(user_id)
        UserScope.new(connection, scope / "users" / user_id)
      end
    end
  end
end
