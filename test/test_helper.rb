# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path("../lib", __dir__)
require "caldotcom"

require "minitest/autorun"

# Load test support files
Dir[File.expand_path("support/**/*.rb", __dir__)].each { |f| require f }

module TestSupport
  # @param options [Hash] Configuration overrides. `max_retries: 0` is the
  #   default here so error-path tests don't pay Connection's exponential
  #   backoff sleep; pass an explicit value to test retry behavior.
  def test_client(**options)
    Caldotcom::Client.new(api_key: "test-api-key", max_retries: 0, **options)
  end

  # @param fake_adapter [TestSupport::FakeAdapter]
  # @param options [Hash] Configuration overrides, forwarded to test_client.
  def client_with_fake_adapter(fake_adapter, **options)
    client = test_client(**options)
    # Replace the connection's memoised Faraday instance with the fake one so
    # no real HTTP is ever attempted.
    client.connection.instance_variable_set(:@faraday, fake_adapter.faraday)
    client
  end
end

class Minitest::Test
  include TestSupport
end
