# frozen_string_literal: true

module Caldotcom
  # Thin façade over Configuration + Connection. Holds no HTTP logic and no
  # path strings — every accessor just constructs a Resources::* with the
  # right Scope. Root accessors are memoised; scoped accessors (`teams(id)`,
  # `organizations(id)`) are not, since memoising them would key a cache on
  # an argument.
  class Client
    attr_reader :configuration, :connection

    CONFIGURATION_DEFAULTS = { base_url: 'https://api.cal.com', client_id: nil, client_secret: nil, api_version: nil,
                               timeout: 30, open_timeout: 10, max_retries: 2, user_agent: nil }.freeze

    # @param api_key [String, nil] overrides the global configuration
    # @param options [Hash] any other Configuration attribute to override
    def self.new(api_key: nil, **options)
      configuration = Configuration.new(**merged_configuration_options(api_key, options))
      raise ConfigurationError, 'api_key is required' if configuration.api_key.nil? || configuration.api_key.to_s.empty?

      super(configuration: configuration, connection: Connection.new(configuration))
    end

    # @param configuration [Configuration] already-built configuration
    # @param connection [Connection] already-built connection for that configuration
    def initialize(configuration:, connection:)
      @configuration = configuration
      @connection = connection
    end

    def me
      @me ||= Resources::Me.new(connection, '/v2/me')
    end

    def bookings
      @bookings ||= Resources::Bookings.new(connection, '/v2/bookings')
    end

    def event_types
      @event_types ||= Resources::EventTypes.new(connection, '/v2/event-types')
    end

    def schedules
      @schedules ||= Resources::Schedules.new(connection, '/v2/schedules')
    end

    def slots
      @slots ||= Resources::Slots.new(connection, '/v2/slots')
    end

    def calendars
      @calendars ||= Resources::Calendars.new(connection, '/v2/calendars')
    end

    def selected_calendars
      @selected_calendars ||= Resources::SelectedCalendars.new(connection, '/v2/selected-calendars')
    end

    def destination_calendars
      @destination_calendars ||= Resources::DestinationCalendars.new(connection, '/v2/destination-calendars')
    end

    def conferencing
      @conferencing ||= Resources::Conferencing.new(connection, '/v2/conferencing')
    end

    def webhooks
      @webhooks ||= Resources::Webhooks.new(connection, '/v2/webhooks')
    end

    def oauth_clients
      @oauth_clients ||= Resources::OauthClients.new(connection, '/v2/oauth-clients', configuration: configuration)
    end

    # Managed-user token refresh. Requires client_secret — raises
    # ConfigurationError here, at accessor-construction time, if missing.
    def oauth
      @oauth ||= Resources::Oauth.new(connection, '/v2/oauth', configuration: configuration)
    end

    def auth
      @auth ||= Resources::Auth.new(connection, '/v2/auth/oauth2')
    end

    def insights
      @insights ||= Resources::Insights.new(connection, '/v2/insights')
    end

    def stripe
      @stripe ||= Resources::Stripe.new(connection, '/v2/stripe')
    end

    def credits
      @credits ||= Resources::Credits.new(connection, '/v2/credits')
    end

    def notifications
      @notifications ||= Resources::Notifications.new(connection, '/v2/notifications')
    end

    def verified_resources
      @verified_resources ||= Resources::VerifiedResources.new(connection, '/v2/verified-resources')
    end

    def routing_forms
      @routing_forms ||= Resources::RoutingForms.new(connection, '/v2/routing-forms')
    end

    def api_keys
      @api_keys ||= Resources::ApiKeys.new(connection, '/v2/api-keys')
    end

    # Arity-overloaded: no id returns the Teams collection, an id returns
    # the scoped TeamScope mount point. See docs/design.md §1.
    def teams(id = nil)
      if id
        Resources::TeamScope.new(connection, Scope.new('/v2/teams') / id)
      else
        @teams ||= Resources::Teams.new(connection, '/v2/teams')
      end
    end

    # Required id — there is no bare GET/POST /v2/organizations.
    def organizations(id)
      Resources::OrganizationScope.new(connection, Scope.new('/v2/organizations') / id)
    end

    class << self
      private

      def merged_configuration_options(api_key, options)
        global = Caldotcom.configuration
        values = { api_key: resolved(api_key, global, :api_key, nil) }
        CONFIGURATION_DEFAULTS.each { |key, default| values[key] = resolved(options[key], global, key, default) }
        values.compact
      end

      def resolved(explicit, global, key, default)
        explicit || global_value(global, key) || default
      end

      def global_value(global, key)
        global&.public_send(key)
      end
    end
  end
end
