# frozen_string_literal: true

module Caldotcom
  # Executes a single Request against a shared Faraday connection. Holds the
  # request, faraday connection, and configuration as instance state so HTTP
  # dispatch logic doesn't thread `request` through every private method's
  # parameter list.
  class RequestDispatch
    SUPPORTED_VERBS = %i[get delete post patch put].freeze

    def initialize(request, faraday, configuration)
      @request = request
      @faraday = faraday
      @configuration = configuration
    end

    def call
      verb = request.verb
      raise ArgumentError, "unsupported verb #{verb}" unless SUPPORTED_VERBS.include?(verb)

      invoke(verb)
    end

    private

    attr_reader :request, :faraday, :configuration

    def invoke(verb)
      return delete_response if verb == :delete

      payload = verb == :get ? request.query : request.body&.to_json
      faraday.public_send(verb, request.path, payload, request_headers)
    end

    def delete_response
      headers = request_headers
      faraday.delete(request.path) do |r|
        r.params = request.query
        r.headers.update(headers)
      end
    end

    def request_headers
      version = request.headers[:api_version] || configuration.api_version
      headers = { 'Content-Type' => 'application/json', 'Accept' => 'application/json' }.merge(auth_headers)
      headers = headers.merge('cal-api-version' => version) if version
      headers.merge(request.headers.except(:api_version))
    end

    def auth_headers
      config = configuration
      headers = {}
      headers['Authorization'] = "Bearer #{config.api_key}" if config.api_key
      headers['x-cal-secret-key'] = config.client_secret if config.client_secret?
      headers['x-cal-client-id'] = config.client_id if config.client_id
      headers
    end
  end
end
