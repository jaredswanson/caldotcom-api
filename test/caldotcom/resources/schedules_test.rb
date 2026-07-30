# frozen_string_literal: true

require "test_helper"

class SchedulesTest < Minitest::Test
  def setup
    @fake = TestSupport::FakeAdapter.new
    @client = client_with_fake_adapter(@fake)
  end

  def test_list_uses_take_skip
    @fake.stub_get("/v2/schedules", { status: "success", data: [{ id: 1, name: "Work hours" }] })

    result = @client.schedules.list(take: 10).to_a

    assert_equal 1, result.size
    assert_kind_of Caldotcom::Types::Schedule, result.first
  end

  def test_get_sends_schedules_api_version
    @fake.stub_get("/v2/schedules/1", { status: "success", data: { id: 1, name: "Work hours" } })

    result = @client.schedules.get(1)

    assert_equal "Work hours", result.name
    assert_equal Caldotcom::ApiVersion::SCHEDULES, @fake.last_request.request_headers["cal-api-version"]
  end

  def test_default_returns_typed_schedule
    @fake.stub_get("/v2/schedules/default", { status: "success", data: { id: 1, is_default: true } })

    result = @client.schedules.default

    assert result.is_default
  end

  def test_availability_nested_types_are_built
    @fake.stub_get("/v2/schedules/1",
                    { status: "success",
                      data: { id: 1, name: "S", availability: [{ days: ["Monday"], startTime: "09:00" }] } })

    result = @client.schedules.get(1)

    assert_equal 1, result.availability.size
    assert_kind_of Caldotcom::Types::ScheduleAvailability, result.availability.first
  end

  def test_delete_sends_schedules_api_version
    @fake.stub_delete("/v2/schedules/1", { status: "success", data: nil })

    @client.schedules.delete(1)

    assert_equal Caldotcom::ApiVersion::SCHEDULES, @fake.last_request.request_headers["cal-api-version"]
  end
end
