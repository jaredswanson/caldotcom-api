# frozen_string_literal: true

require "test_helper"

# limit/cursor — bookings.list uses this strategy; hasMore is authoritative.
class PaginationLimitCursorTest < Minitest::Test
  include TestSupport::PaginationTestHelpers

  def setup
    @fake = TestSupport::FakeAdapter.new
    @client = client_with_fake_adapter(@fake)
  end

  def assert_single_result_single_request(result)
    assert_equal 1, result.size
    assert_equal 1, @fake.requests.size
  end

  def bookings_list_result
    @client.bookings.list.to_a
  end

  def test_limit_cursor_stops_when_has_more_false
    @fake.stub_get("/v2/bookings",
                    { status: "success", data: [{ uid: "abc" }],
                      pagination: { nextCursor: nil, hasMore: false } })

    assert_single_result_single_request(bookings_list_result)
  end

  def build_cursor_stubs(page1, page2)
    responses = [page1, page2]
    stubs = Faraday::Adapter::Test::Stubs.new
    stubs.get("/v2/bookings") { |_env| json_page_response(responses.shift) }
    stubs
  end

  def cursor_page_open
    { status: "success", data: [{ uid: "a" }], pagination: { nextCursor: "cursor-2", hasMore: true } }
  end

  def cursor_page_close
    { status: "success", data: [{ uid: "b" }], pagination: { nextCursor: nil, hasMore: false } }
  end

  def test_limit_cursor_follows_next_cursor_until_has_more_false
    install_faraday_stubs(@client, build_cursor_stubs(cursor_page_open, cursor_page_close))
    result = @client.bookings.list.to_a
    assert_equal %w[a b], result.map(&:uid)
  end

  def test_limit_cursor_stops_when_next_cursor_nil_even_if_has_more_true
    @fake.stub_get("/v2/bookings",
                    { status: "success", data: [{ uid: "abc" }],
                      pagination: { nextCursor: nil, hasMore: true } })

    assert_single_result_single_request(bookings_list_result)
  end
end
