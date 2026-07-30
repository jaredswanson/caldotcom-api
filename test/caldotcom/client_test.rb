# frozen_string_literal: true

require "test_helper"

class ClientTest < Minitest::Test
  def test_raises_configuration_error_without_api_key
    Caldotcom.instance_variable_set(:@configuration, nil)

    assert_raises(Caldotcom::ConfigurationError) { Caldotcom::Client.new }
  end

  def test_accepts_explicit_api_key
    client = Caldotcom::Client.new(api_key: "explicit-key")

    assert_equal "explicit-key", client.configuration.api_key
  end

  def test_root_accessors_are_memoised
    client = test_client

    assert_same client.bookings, client.bookings
    assert_same client.event_types, client.event_types
    assert_same client.teams, client.teams
  end

  def test_teams_arity_overload_returns_collection_without_id
    client = test_client

    assert_instance_of Caldotcom::Resources::Teams, client.teams
  end

  def test_teams_arity_overload_returns_scope_with_id
    client = test_client

    scope = client.teams(42)
    assert_instance_of Caldotcom::Resources::TeamScope, scope
    refute_same scope, client.teams(42), "scoped accessors must not be memoised"
  end

  def test_organizations_requires_id
    client = test_client

    scope = client.organizations(9)
    assert_instance_of Caldotcom::Resources::OrganizationScope, scope
  end

  def test_oauth_clients_accessor_does_not_require_secret
    client = test_client

    assert_instance_of Caldotcom::Resources::OauthClients, client.oauth_clients
  end

  def test_oauth_accessor_raises_configuration_error_without_client_secret
    client = test_client

    assert_raises(Caldotcom::ConfigurationError) { client.oauth }
  end

  def test_oauth_accessor_succeeds_with_client_secret
    client = test_client(client_secret: "secret")

    assert_instance_of Caldotcom::Resources::Oauth, client.oauth
  end

  def test_oauth_clients_users_and_webhooks_require_client_secret
    client = test_client

    assert_raises(Caldotcom::ConfigurationError) { client.oauth_clients.users("c1") }
    assert_raises(Caldotcom::ConfigurationError) { client.oauth_clients.webhooks("c1") }
  end

  def test_oauth_clients_users_and_webhooks_succeed_with_client_secret
    client = test_client(client_secret: "secret")

    assert_instance_of Caldotcom::Resources::ManagedUsers, client.oauth_clients.users("c1")
    assert_instance_of Caldotcom::Resources::Webhooks, client.oauth_clients.webhooks("c1")
  end
end
