# frozen_string_literal: true

require "test_helper"

class PaginationTest < Minitest::Test
  def setup
    @fake = TestSupport::FakeAdapter.new
    @client = client_with_fake_adapter(@fake)
  end

  # take/skip — event_types.list uses this strategy.
  def test_take_skip_stops_when_page_smaller_than_take
    @fake.stub_get("/v2/event-types",
                    { status: "success", data: [{ id: 1 }, { id: 2 }] })

    result = @client.event_types.list(take: 5).to_a

    assert_equal 2, result.size
    assert_equal 1, @fake.requests.size
    assert_nil @fake.requests.first.params["skip"]
  end

  def test_take_skip_paginates_across_pages
    first_page = Array.new(2) { |i| { id: i } }
    second_page = [{ id: 99 }]
    calls = 0
    @fake_stubs = nil
    stubs = Faraday::Adapter::Test::Stubs.new
    stubs.get("/v2/event-types") do |env|
      calls += 1
      body = env.params["skip"].nil? || env.params["skip"] == "0" ? first_page : second_page
      [200, { "Content-Type" => "application/json" }, { status: "success", data: body }.to_json]
    end
    faraday = Faraday.new { |c| c.adapter :test, stubs }
    @client.connection.instance_variable_set(:@faraday, faraday)

    result = @client.event_types.list(take: 2).to_a

    assert_equal 3, result.size
    assert_equal 2, calls
  end

  # limit/cursor — bookings.list uses this strategy; hasMore is authoritative.
  def test_limit_cursor_stops_when_has_more_false
    @fake.stub_get("/v2/bookings",
                    { status: "success", data: [{ uid: "abc" }],
                      pagination: { nextCursor: nil, hasMore: false } })

    result = @client.bookings.list.to_a

    assert_equal 1, result.size
    assert_equal 1, @fake.requests.size
  end

  def test_limit_cursor_follows_next_cursor_until_has_more_false
    page1 = { status: "success", data: [{ uid: "a" }],
              pagination: { nextCursor: "cursor-2", hasMore: true } }
    page2 = { status: "success", data: [{ uid: "b" }],
              pagination: { nextCursor: nil, hasMore: false } }
    responses = [page1, page2]
    stubs = Faraday::Adapter::Test::Stubs.new
    stubs.get("/v2/bookings") do |_env|
      body = responses.shift
      [200, { "Content-Type" => "application/json" }, body.to_json]
    end
    faraday = Faraday.new { |c| c.adapter :test, stubs }
    @client.connection.instance_variable_set(:@faraday, faraday)

    result = @client.bookings.list.to_a

    assert_equal %w[a b], result.map(&:uid)
  end

  def test_limit_cursor_stops_when_next_cursor_nil_even_if_has_more_true
    @fake.stub_get("/v2/bookings",
                    { status: "success", data: [{ uid: "abc" }],
                      pagination: { nextCursor: nil, hasMore: true } })

    result = @client.bookings.list.to_a

    assert_equal 1, result.size
    assert_equal 1, @fake.requests.size
  end

  # limit/offset — oauth_clients.users(id).list uses this strategy.
  def test_limit_offset_stops_when_page_smaller_than_limit
    @client_with_secret = client_with_fake_adapter(@fake, client_secret: "secret")
    @fake.stub_get("/v2/oauth-clients/client-1/users",
                    { status: "success", data: [{ id: "u1" }] })

    result = @client_with_secret.oauth_clients.users("client-1").list(limit: 10).to_a

    assert_equal 1, result.size
    assert_equal 1, @fake.requests.size
  end

  def test_limit_offset_paginates_across_pages
    first_page = [{ id: "u1" }, { id: "u2" }]
    second_page = [{ id: "u3" }]
    stubs = Faraday::Adapter::Test::Stubs.new
    stubs.get("/v2/oauth-clients/client-1/users") do |env|
      body = (env.params["offset"] || "0") == "0" ? first_page : second_page
      [200, { "Content-Type" => "application/json" }, { status: "success", data: body }.to_json]
    end
    faraday = Faraday.new { |c| c.adapter :test, stubs }
    client = client_with_fake_adapter(@fake, client_secret: "secret")
    client.connection.instance_variable_set(:@faraday, faraday)

    result = client.oauth_clients.users("client-1").list(limit: 2).to_a

    assert_equal 3, result.size
  end

  def test_page_is_lazy_and_performs_no_http_until_iterated
    @fake.stub_get("/v2/event-types", { status: "success", data: [{ id: 1 }] })

    page = @client.event_types.list
    assert_equal 0, @fake.requests.size

    page.first
    assert_equal 1, @fake.requests.size
  end

  def test_each_page_yields_arrays
    @fake.stub_get("/v2/event-types", { status: "success", data: [{ id: 1 }, { id: 2 }] })

    pages = @client.event_types.list(take: 10).each_page.to_a

    assert_equal 1, pages.size
    assert_kind_of Array, pages.first
    assert_equal 2, pages.first.size
  end
end
