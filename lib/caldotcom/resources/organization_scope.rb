# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mount point for the ~12 sub-resources hanging off a single
    # organization id. Constructed by `client.organizations(id)`. Required
    # id — there is no bare `client.organizations`.
    class OrganizationScope < Base
      def attributes
        Attributes.new(connection, scope / "attributes")
      end

      def bookings
        ScopedBookings.new(connection, scope / "bookings")
      end

      def delegation_credentials
        DelegationCredentials.new(connection, scope / "delegation-credentials")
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

      # Arity-overloaded like the root `teams` accessor (§1): no id returns
      # the collection, an id returns the scoped team.
      def teams(id = nil)
        id ? TeamScope.new(connection, scope / "teams" / id) : Teams.new(connection, scope / "teams")
      end

      # Arity-overloaded: no id returns the Users collection, an id returns
      # the UserScope mount point.
      def users(id = nil)
        id ? UserScope.new(connection, scope / "users" / id) : Users.new(connection, scope / "users")
      end

      def webhooks
        Webhooks.new(connection, scope / "webhooks")
      end

      def ooo
        Ooo.new(connection, scope / "ooo")
      end

      # Managed organizations mount — same Organizations class, deeper scope.
      def organizations
        Organizations.new(connection, scope / "organizations")
      end
    end
  end
end
