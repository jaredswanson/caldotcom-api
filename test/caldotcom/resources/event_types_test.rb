# frozen_string_literal: true

require 'test_helper'

class EventTypesTest < Minitest::Test
  def setup
    @fake = TestSupport::FakeAdapter.new
    @client = client_with_fake_adapter(@fake)
  end

  def test_list_uses_take_skip_and_no_default_api_version
    @fake.stub_get('/v2/event-types', { status: 'success', data: [{ id: 1, title: 'A' }] })

    result = @client.event_types.list(take: 10).to_a

    assert_equal 1, result.size
    assert_kind_of Caldotcom::Types::EventType, result.first
    assert_nil @fake.last_request.request_headers['cal-api-version']
  end

  def test_get_returns_typed_event_type
    @fake.stub_get('/v2/event-types/1', { status: 'success', data: { id: 1, title: 'A' } })

    result = @client.event_types.get(1)

    assert_equal 1, result.id
    assert_equal 'A', result.title
  end

  def test_create_sends_event_types_write_api_version
    @fake.stub_post('/v2/event-types', { status: 'success', data: { id: 2, title: 'B' } })

    @client.event_types.create(title: 'B', length_in_minutes: 30)

    assert_equal Caldotcom::ApiVersion::EVENT_TYPES_WRITE, @fake.last_request.request_headers['cal-api-version']
  end

  def test_update_sends_event_types_write_api_version
    @fake.stub_patch('/v2/event-types/2', { status: 'success', data: { id: 2, title: 'C' } })

    @client.event_types.update(2, title: 'C')

    assert_equal Caldotcom::ApiVersion::EVENT_TYPES_WRITE, @fake.last_request.request_headers['cal-api-version']
  end

  def test_delete_unwraps_response
    @fake.stub_delete('/v2/event-types/2', { status: 'success', data: { id: 2 } })

    result = @client.event_types.delete(2)

    assert_equal({ id: 2 }, result)
  end

  def test_history_uses_limit_cursor_pagination
    @fake.stub_get('/v2/event-types/2/history',
                   { status: 'success', data: [{ id: 'h1' }],
                     pagination: { nextCursor: nil, hasMore: false } })

    result = @client.event_types.history(2).to_a

    assert_equal 1, result.size
  end

  def test_webhooks_returns_scoped_webhooks_resource
    assert_instance_of Caldotcom::Resources::Webhooks, @client.event_types.webhooks(2)
  end

  def test_private_links_returns_scoped_resource
    assert_instance_of Caldotcom::Resources::PrivateLinks, @client.event_types.private_links(2)
  end

  def test_unprocessable_entity_raised_on_four_hundred_twenty_two
    @fake.stub_error(:post, '/v2/event-types', status: 422)

    assert_raises(Caldotcom::UnprocessableEntityError) { @client.event_types.create(title: '') }
  end
end
