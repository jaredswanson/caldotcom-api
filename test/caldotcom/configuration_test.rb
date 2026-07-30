# frozen_string_literal: true

require "test_helper"

class ConfigurationTest < Minitest::Test
  def test_defaults
    config = Caldotcom::Configuration.new(api_key: "k")

    assert_equal "https://api.cal.com", config.base_url
    assert_equal 30, config.timeout
    assert_equal 10, config.open_timeout
    assert_equal 2, config.max_retries
    assert_nil config.api_version
    assert_nil config.client_id
    assert_nil config.client_secret
  end

  def test_client_secret_predicate_false_when_nil_or_blank
    refute Caldotcom::Configuration.new(api_key: "k", client_secret: nil).client_secret?
    refute Caldotcom::Configuration.new(api_key: "k", client_secret: "").client_secret?
  end

  def test_client_secret_predicate_true_when_present
    assert Caldotcom::Configuration.new(api_key: "k", client_secret: "s").client_secret?
  end

  def test_global_configure_builds_frozen_configuration
    Caldotcom.configure do |c|
      c.api_key = "global-key"
      c.client_secret = "global-secret"
    end

    assert_equal "global-key", Caldotcom.configuration.api_key
    assert_equal "global-secret", Caldotcom.configuration.client_secret
  ensure
    Caldotcom.instance_variable_set(:@configuration, nil)
  end
end
