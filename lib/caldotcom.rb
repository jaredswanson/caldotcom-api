# frozen_string_literal: true

require 'zeitwerk'
require_relative 'caldotcom/version'

loader = Zeitwerk::Loader.for_gem
loader.ignore("#{__dir__}/caldotcom/version.rb")
loader.ignore("#{__dir__}/caldotcom/errors.rb")
loader.setup
require_relative 'caldotcom/errors'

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
      @base_url = 'https://api.cal.com'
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
