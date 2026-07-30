# frozen_string_literal: true

require "test_helper"

class MeTest < Minitest::Test
  def setup
    @fake = TestSupport::FakeAdapter.new
    @client = client_with_fake_adapter(@fake)
  end

  def test_get_returns_typed_user
    @fake.stub_get("/v2/me", { status: "success", data: { id: 1, email: "a@b.com" } })

    result = @client.me.get

    assert_kind_of Caldotcom::Types::User, result
    assert_equal "a@b.com", result.email
  end

  def test_update_patches
    @fake.stub_patch("/v2/me", { status: "success", data: { id: 1, email: "new@b.com" } })

    result = @client.me.update(email: "new@b.com")

    assert_equal "new@b.com", result.email
  end

  def test_booking_limits_returns_scoped_resource
    assert_instance_of Caldotcom::Resources::BookingLimits, @client.me.booking_limits
  end

  def test_ooo_returns_scoped_resource
    assert_instance_of Caldotcom::Resources::Ooo, @client.me.ooo
  end

  def test_authorization_header_sent
    @fake.stub_get("/v2/me", { status: "success", data: { id: 1 } })

    @client.me.get

    assert_equal "Bearer test-api-key", @fake.last_request.request_headers["Authorization"]
  end
end
