# frozen_string_literal: true

require "test_helper"

# Covers the 13 oauth-client-secret-gated operations: Resources::Oauth#refresh
# and Resources::OauthClients#users/#webhooks (which mount ManagedUsers and
# Webhooks, themselves fully covered elsewhere).
class OauthGatedTest < Minitest::Test
  def setup
    @fake = TestSupport::FakeAdapter.new
  end

  def test_oauth_refresh_raises_configuration_error_without_secret
    client = client_with_fake_adapter(@fake)

    assert_raises(Caldotcom::ConfigurationError) { client.oauth }
  end

  def test_oauth_refresh_succeeds_with_secret
    client = client_with_fake_adapter(@fake, client_secret: "secret")
    @fake.stub_post("/v2/oauth/client-1/refresh",
                     { status: "success", data: { accessToken: "tok", refreshToken: "rtok" } })

    result = client.oauth.refresh("client-1")

    assert_kind_of Caldotcom::Types::Tokens, result
    assert_equal "secret", @fake.last_request.request_headers["x-cal-secret-key"]
  end

  def test_oauth_clients_managed_users_list_requires_secret
    client = client_with_fake_adapter(@fake)

    assert_raises(Caldotcom::ConfigurationError) { client.oauth_clients.users("c1") }
  end

  def test_oauth_clients_managed_users_list_with_secret
    client = client_with_fake_adapter(@fake, client_secret: "secret")
    @fake.stub_get("/v2/oauth-clients/c1/users", { status: "success", data: [{ id: "u1" }] })

    result = client.oauth_clients.users("c1").list(limit: 10).to_a

    assert_equal 1, result.size
    assert_kind_of Caldotcom::Types::ManagedUser, result.first
  end

  def test_managed_users_force_refresh_returns_tokens
    client = client_with_fake_adapter(@fake, client_secret: "secret")
    @fake.stub_post("/v2/oauth-clients/c1/users/u1/force-refresh",
                     { status: "success", data: { accessToken: "a", refreshToken: "b" } })

    result = client.oauth_clients.users("c1").force_refresh("u1")

    assert_kind_of Caldotcom::Types::Tokens, result
  end

  def test_oauth_clients_webhooks_requires_secret
    client = client_with_fake_adapter(@fake)

    assert_raises(Caldotcom::ConfigurationError) { client.oauth_clients.webhooks("c1") }
  end

  def test_oauth_clients_own_crud_does_not_require_secret
    client = client_with_fake_adapter(@fake)
    @fake.stub_get("/v2/oauth-clients", { status: "success", data: [] })

    assert_equal [], client.oauth_clients.list
  end

  def test_x_cal_client_id_header_sent_when_configured
    client = client_with_fake_adapter(@fake, client_secret: "secret", client_id: "client-abc")
    @fake.stub_get("/v2/oauth-clients", { status: "success", data: [] })

    client.oauth_clients.list

    assert_equal "client-abc", @fake.last_request.request_headers["x-cal-client-id"]
  end
end
