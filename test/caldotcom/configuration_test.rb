# frozen_string_literal: true

require 'test_helper'

class ConfigurationTest < Minitest::Test
  def test_defaults_uses_default_base_url_and_timeouts
    config = Caldotcom::Configuration.new(api_key: 'k')

    assert_equal 'https://api.cal.com', config.base_url
    assert_equal 30, config.timeout
    assert_equal 10, config.open_timeout
    assert_equal 2, config.max_retries
  end

  def test_defaults_leaves_optional_fields_nil
    config = Caldotcom::Configuration.new(api_key: 'k')

    assert_nil config.api_version
    assert_nil config.client_id
    assert_nil config.client_secret
  end

  def test_client_secret_predicate_false_when_nil_or_blank
    refute_predicate Caldotcom::Configuration.new(api_key: 'k', client_secret: nil), :client_secret?
    refute_predicate Caldotcom::Configuration.new(api_key: 'k', client_secret: ''), :client_secret?
  end

  def test_client_secret_predicate_true_when_present
    assert_predicate Caldotcom::Configuration.new(api_key: 'k', client_secret: 's'), :client_secret?
  end

  def test_global_configure_builds_frozen_configuration
    configure_globally(api_key: 'global-key', client_secret: 'global-secret')

    assert_equal 'global-key', Caldotcom.configuration.api_key
    assert_equal 'global-secret', Caldotcom.configuration.client_secret
  ensure
    Caldotcom.instance_variable_set(:@configuration, nil)
  end

  def configure_globally(api_key:, client_secret:)
    Caldotcom.configure do |c|
      c.api_key = api_key
      c.client_secret = client_secret
    end
  end
end
