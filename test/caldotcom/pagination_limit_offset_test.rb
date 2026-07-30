# frozen_string_literal: true

require "test_helper"

# limit/offset — oauth_clients.users(id).list uses this strategy.
class PaginationLimitOffsetTest < Minitest::Test
  include TestSupport::PaginationTestHelpers

  def setup
    @fake = TestSupport::FakeAdapter.new
    @client = client_with_fake_adapter(@fake)
  end

  def assert_single_result_single_request(result)
    assert_equal 1, result.size
    assert_equal 1, @fake.requests.size
  end

  def test_limit_offset_stops_when_page_smaller_than_limit
    @client_with_secret = client_with_fake_adapter(@fake, client_secret: "secret")
    @fake.stub_get("/v2/oauth-clients/client-1/users",
                    { status: "success", data: [{ id: "u1" }] })

    result = @client_with_secret.oauth_clients.users("client-1").list(limit: 10).to_a

    assert_single_result_single_request(result)
  end

  def limit_offset_page_body(env, first_page, second_page)
    (env.params["offset"] || "0") == "0" ? first_page : second_page
  end

  def build_offset_stubs(first_page, second_page)
    stubs = Faraday::Adapter::Test::Stubs.new
    stubs.get("/v2/oauth-clients/client-1/users") do |env|
      json_page_response({ status: "success", data: limit_offset_page_body(env, first_page, second_page) })
    end
    stubs
  end

  def paginate_limit_offset(first_page, second_page)
    client = client_with_fake_adapter(@fake, client_secret: "secret")
    install_faraday_stubs(client, build_offset_stubs(first_page, second_page))
    client.oauth_clients.users("client-1").list(limit: 2).to_a
  end

  def test_limit_offset_paginates_across_pages
    first_page = [{ id: "u1" }, { id: "u2" }]
    second_page = [{ id: "u3" }]
    result = paginate_limit_offset(first_page, second_page)
    assert_equal 3, result.size
  end
end
