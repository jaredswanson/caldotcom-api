# frozen_string_literal: true

require 'test_helper'

# take/skip — event_types.list uses this strategy.
class PaginationTakeSkipTest < Minitest::Test
  include TestSupport::PaginationTestHelpers

  def setup
    @fake = TestSupport::FakeAdapter.new
    @client = client_with_fake_adapter(@fake)
  end

  def test_take_skip_stops_when_page_smaller_than_take
    @fake.stub_get('/v2/event-types', { status: 'success', data: [{ id: 1 }, { id: 2 }] })

    result = @client.event_types.list(take: 5).to_a

    assert_equal 2, result.size
    assert_equal 1, @fake.requests.size
    assert_nil @fake.requests.first.params['skip']
  end

  def take_skip_page_body(env, first_page, second_page)
    env.params['skip'].nil? || env.params['skip'] == '0' ? first_page : second_page
  end

  def build_take_skip_stubs(first_page, second_page, counter)
    stubs = Faraday::Adapter::Test::Stubs.new
    stubs.get('/v2/event-types') do |env|
      json_page_response({ status: 'success', data: take_skip_page_body(env, first_page, second_page) }).tap do
        counter.push(true)
      end
    end
    stubs
  end

  def paginate_take_skip(first_page, second_page)
    counter = []
    install_faraday_stubs(@client, build_take_skip_stubs(first_page, second_page, counter))
    result = @client.event_types.list(take: 2).to_a
    [result, counter.size]
  end

  def test_take_skip_paginates_across_pages
    first_page = Array.new(2) { |i| { id: i } }
    second_page = [{ id: 99 }]
    result, calls = paginate_take_skip(first_page, second_page)
    assert_equal 3, result.size
    assert_equal 2, calls
  end
end
