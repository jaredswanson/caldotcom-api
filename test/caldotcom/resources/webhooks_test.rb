# frozen_string_literal: true

require "test_helper"

class WebhooksTest < Minitest::Test
  def setup
    @fake = TestSupport::FakeAdapter.new
    @client = client_with_fake_adapter(@fake)
  end

  def test_list_returns_typed_webhooks
    @fake.stub_get("/v2/webhooks", { status: "success", data: [{ id: "w1", active: true }] })

    result = @client.webhooks.list(take: 10).to_a

    assert_equal 1, result.size
    assert_kind_of Caldotcom::Types::Webhook, result.first
    assert result.first.active
  end

  def test_create_posts_body
    @fake.stub_post("/v2/webhooks", { status: "success", data: { id: "w2" } })

    result = @client.webhooks.create(subscriber_url: "https://example.com/hook", active: true)

    assert_equal "w2", result.id
  end

  def test_delete_all_hits_collection_path
    @fake.stub_delete("/v2/webhooks", { status: "success", data: nil })

    @client.webhooks.delete_all

    assert_equal "/v2/webhooks", @fake.last_request.url.path
  end

  def test_delete_hits_member_path
    @fake.stub_delete("/v2/webhooks/w1", { status: "success", data: nil })

    @client.webhooks.delete("w1")

    assert_equal "/v2/webhooks/w1", @fake.last_request.url.path
  end

  def test_mounted_under_event_type_uses_nested_path
    @fake.stub_get("/v2/event-types/2/webhooks", { status: "success", data: [] })

    result = @client.event_types.webhooks(2).list.to_a

    assert_empty result
    assert_equal "/v2/event-types/2/webhooks", @fake.last_request.url.path
  end
end
