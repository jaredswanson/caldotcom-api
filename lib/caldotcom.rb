# frozen_string_literal: true

require_relative "caldotcom/version"
require_relative "caldotcom/errors"
require_relative "caldotcom/scope"
require_relative "caldotcom/key_transform"
require_relative "caldotcom/request"
require_relative "caldotcom/response"
require_relative "caldotcom/configuration"
require_relative "caldotcom/request_dispatch"
require_relative "caldotcom/connection"
require_relative "caldotcom/api_version"

require_relative "caldotcom/pagination/take_skip"
require_relative "caldotcom/pagination/limit_cursor"
require_relative "caldotcom/pagination/limit_offset"
require_relative "caldotcom/pagination/page"

require_relative "caldotcom/types/support"
require_relative "caldotcom/types/attendee"
require_relative "caldotcom/types/attribute_option"
require_relative "caldotcom/types/attribute"
require_relative "caldotcom/types/booking_host"
require_relative "caldotcom/types/booking"
require_relative "caldotcom/types/busy_time"
require_relative "caldotcom/types/calendar"
require_relative "caldotcom/types/conferencing_app"
require_relative "caldotcom/types/credits"
require_relative "caldotcom/types/delegation_credential"
require_relative "caldotcom/types/event_type"
require_relative "caldotcom/types/location"
require_relative "caldotcom/types/managed_user"
require_relative "caldotcom/types/membership"
require_relative "caldotcom/types/oauth_client"
require_relative "caldotcom/types/ooo_entry"
require_relative "caldotcom/types/organization"
require_relative "caldotcom/types/organization_role"
require_relative "caldotcom/types/permission"
require_relative "caldotcom/types/private_link"
require_relative "caldotcom/types/routing_form"
require_relative "caldotcom/types/routing_form_response"
require_relative "caldotcom/types/schedule_availability"
require_relative "caldotcom/types/schedule"
require_relative "caldotcom/types/slot"
require_relative "caldotcom/types/slot_reservation"
require_relative "caldotcom/types/team"
require_relative "caldotcom/types/tokens"
require_relative "caldotcom/types/user"
require_relative "caldotcom/types/verified_email"
require_relative "caldotcom/types/verified_phone"
require_relative "caldotcom/types/webhook"
require_relative "caldotcom/types/workflow"

require_relative "caldotcom/resources/base"
require_relative "caldotcom/resources/api_keys"
require_relative "caldotcom/resources/attendees"
require_relative "caldotcom/resources/attribute_options"
require_relative "caldotcom/resources/attributes"
require_relative "caldotcom/resources/auth"
require_relative "caldotcom/resources/booking_limits"
require_relative "caldotcom/resources/bookings"
require_relative "caldotcom/resources/calendars"
require_relative "caldotcom/resources/conferencing"
require_relative "caldotcom/resources/credits"
require_relative "caldotcom/resources/delegation_credentials"
require_relative "caldotcom/resources/destination_calendars"
require_relative "caldotcom/resources/email_verification"
require_relative "caldotcom/resources/event_types"
require_relative "caldotcom/resources/ics_feed"
require_relative "caldotcom/resources/insights"
require_relative "caldotcom/resources/managed_users"
require_relative "caldotcom/resources/memberships"
require_relative "caldotcom/resources/me"
require_relative "caldotcom/resources/notifications"
require_relative "caldotcom/resources/oauth_clients"
require_relative "caldotcom/resources/oauth"
require_relative "caldotcom/resources/ooo"
require_relative "caldotcom/resources/organization_scope"
require_relative "caldotcom/resources/organizations"
require_relative "caldotcom/resources/permissions"
require_relative "caldotcom/resources/private_links"
require_relative "caldotcom/resources/roles"
require_relative "caldotcom/resources/routing_form_responses"
require_relative "caldotcom/resources/routing_forms"
require_relative "caldotcom/resources/routing_forms_scoped"
require_relative "caldotcom/resources/routing_form_workflows"
require_relative "caldotcom/resources/schedules"
require_relative "caldotcom/resources/scoped_bookings"
require_relative "caldotcom/resources/selected_calendars"
require_relative "caldotcom/resources/slot_reservations"
require_relative "caldotcom/resources/slots"
require_relative "caldotcom/resources/stripe"
require_relative "caldotcom/resources/team_scope"
require_relative "caldotcom/resources/teams"
require_relative "caldotcom/resources/user_scope"
require_relative "caldotcom/resources/users"
require_relative "caldotcom/resources/verified_emails"
require_relative "caldotcom/resources/verified_phones"
require_relative "caldotcom/resources/verified_resources"
require_relative "caldotcom/resources/webhooks"
require_relative "caldotcom/resources/workflows"

require_relative "caldotcom/client"

# Ruby wrapper for the Cal.com API v2.
#
# @example
#   Caldotcom.configure do |c|
#     c.api_key = ENV["CAL_API_KEY"]
#   end
#
#   client = Caldotcom::Client.new
#   client.bookings.list(status: "upcoming").first(10)
module Caldotcom
  class << self
    # @return [Configuration, nil] the global configuration, or nil if
    #   `.configure` has never been called.
    attr_reader :configuration

    # Sets the global Configuration used by `Client.new` when no
    # per-instance overrides are given.
    #
    # @yieldparam builder [ConfigurationBuilder]
    def configure
      builder = ConfigurationBuilder.new
      yield builder
      @configuration = builder.to_configuration
    end
  end

  # Mutable builder yielded by `Caldotcom.configure`, converted to a frozen
  # Configuration once the block returns.
  class ConfigurationBuilder
    attr_accessor :api_key, :base_url, :client_id, :client_secret, :api_version,
                  :timeout, :open_timeout, :max_retries, :user_agent

    def initialize
      @base_url = "https://api.cal.com"
      @timeout = 30
      @open_timeout = 10
      @max_retries = 2
      @user_agent = "caldotcom-api/#{Caldotcom::VERSION}"
    end

    def to_configuration
      Configuration.new(
        api_key: api_key, base_url: base_url, client_id: client_id,
        client_secret: client_secret, api_version: api_version, timeout: timeout,
        open_timeout: open_timeout, max_retries: max_retries, user_agent: user_agent
      )
    end
  end
end
