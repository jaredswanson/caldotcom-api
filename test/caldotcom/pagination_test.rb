# frozen_string_literal: true

require 'test_helper'

# Strategy-agnostic behavior of Pagination::Page (laziness, #each_page).
# Strategy-specific behavior lives in pagination_take_skip_test.rb,
# pagination_limit_cursor_test.rb, and pagination_limit_offset_test.rb.
class PaginationTest < Minitest::Test
  include TestSupport::PaginationTestHelpers

  def setup
    @fake = TestSupport::FakeAdapter.new
    @client = client_with_fake_adapter(@fake)
  end

  def test_page_is_lazy_and_performs_no_http_until_iterated
    @fake.stub_get('/v2/event-types', { status: 'success', data: [{ id: 1 }] })

    page = @client.event_types.list
    assert_equal 0, @fake.requests.size

    page.first
    assert_equal 1, @fake.requests.size
  end

  def test_each_page_yields_arrays
    @fake.stub_get('/v2/event-types', { status: 'success', data: [{ id: 1 }, { id: 2 }] })

    pages = @client.event_types.list(take: 10).each_page.to_a

    assert_equal 1, pages.size
    assert_kind_of Array, pages.first
    assert_equal 2, pages.first.size
  end
end
