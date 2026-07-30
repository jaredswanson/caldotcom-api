# frozen_string_literal: true

require "test_helper"

class SlotsTest < Minitest::Test
  def setup
    @fake = TestSupport::FakeAdapter.new
    @client = client_with_fake_adapter(@fake)
  end

  # GET /v2/slots has no response schema — list returns the raw body,
  # unwrapped, per docs/design.md §5 rule 3.
  def test_list_returns_raw_body_without_envelope_unwrapping
    @fake.stub_get("/v2/slots", { "2026-01-01" => [{ "time" => "10:00" }] })

    result = @client.slots.list(eventTypeId: 5)

    # Connection deep-symbolizes all parsed JSON keys, including this
    # response's date-keyed hash.
    assert_equal({ :"2026-01-01" => [{ time: "10:00" }] }, result)
  end

  def test_list_sends_slots_api_version
    @fake.stub_get("/v2/slots", {})

    @client.slots.list

    assert_equal Caldotcom::ApiVersion::SLOTS, @fake.last_request.request_headers["cal-api-version"]
  end

  def test_reservations_returns_scoped_resource
    assert_instance_of Caldotcom::Resources::SlotReservations, @client.slots.reservations
  end
end
