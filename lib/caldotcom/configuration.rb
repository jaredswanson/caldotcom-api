# frozen_string_literal: true

module Caldotcom
  # Immutable configuration for a Client. Built either globally via
  # `Caldotcom.configure` or per-instance via `Client.new(**overrides)`.
  Configuration = Data.define(
    :api_key, :base_url, :client_id, :client_secret, :api_version,
    :timeout, :open_timeout, :max_retries, :user_agent
  ) do
    def initialize(**overrides)
      super(**default_attrs.merge(overrides))
    end

    # @return [Boolean] whether client_secret is present and non-blank.
    def client_secret?
      !client_secret.nil? && !client_secret.to_s.empty?
    end

    private

    def default_attrs
      { api_key: nil, base_url: "https://api.cal.com", client_id: nil, client_secret: nil,
        api_version: nil, timeout: 30, open_timeout: 10, max_retries: 2,
        user_agent: "caldotcom-api/#{Caldotcom::VERSION}" }
    end
  end
end
