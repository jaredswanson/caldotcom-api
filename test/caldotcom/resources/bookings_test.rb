# frozen_string_literal: true

require "test_helper"
require "json"

class BookingsTest < Minitest::Test
  def setup
    @fake = TestSupport::FakeAdapter.new
    @client = client_with_fake_adapter(@fake)
  end

  def stub_bookings_list_page
    @fake.stub_get("/v2/bookings",
                    { status: "success", data: [{ uid: "b1", status: "accepted" }],
                      pagination: { nextCursor: nil, hasMore: false } })
  end

  def assert_bookings_list_payload(result)
    assert_equal 1, result.size
    assert_kind_of Caldotcom::Types::Booking, result.first
    assert_equal "b1", result.first.uid
  end

  def test_list_sends_bookings_list_api_version_and_returns_typed_page
    stub_bookings_list_page

    result = @client.bookings.list(status: "upcoming").to_a

    assert_bookings_list_payload(result)
    assert_equal Caldotcom::ApiVersion::BOOKINGS_LIST, @fake.last_request.request_headers["cal-api-version"]
    assert_equal "upcoming", @fake.last_request.params["status"]
  end

  def test_get_sends_bookings_v2_api_version
    @fake.stub_get("/v2/bookings/b1", { status: "success", data: { uid: "b1" } })

    result = @client.bookings.get("b1")

    assert_equal "b1", result.uid
    assert_equal Caldotcom::ApiVersion::BOOKINGS_V2, @fake.last_request.request_headers["cal-api-version"]
  end

  def create_booking_and_parsed_body
    @fake.stub_post("/v2/bookings", { status: "success", data: { uid: "new-1" } })
    result = @client.bookings.create(event_type_id: 5)
    [result, JSON.parse(@fake.last_request.body)]
  end

  def test_create_posts_body_and_returns_typed_booking
    result, body = create_booking_and_parsed_body

    assert_equal "new-1", result.uid
    assert_equal 5, body["eventTypeId"]
    refute body.key?("event_type_id")
  end

  def test_cancel_posts_to_cancel_path
    @fake.stub_post("/v2/bookings/b1/cancel", { status: "success", data: { message: "ok" } })

    result = @client.bookings.cancel("b1", cancellationReason: "conflict")

    assert_equal "ok", result[:message]
    assert_equal "/v2/bookings/b1/cancel", @fake.last_request.url.path
  end

  def test_reschedule_returns_typed_booking
    @fake.stub_post("/v2/bookings/b1/reschedule", { status: "success", data: { uid: "b1-r" } })

    result = @client.bookings.reschedule("b1", start: "2026-01-01T10:00:00Z")

    assert_equal "b1-r", result.uid
  end

  def test_not_found_raises_not_found_error
    @fake.stub_error(:get, "/v2/bookings/missing", status: 404)

    assert_raises(Caldotcom::NotFoundError) { @client.bookings.get("missing") }
  end

  def test_recordings_returns_unwrapped_data_without_typing
    @fake.stub_get("/v2/bookings/b1/recordings", { status: "success", data: [{ id: "rec-1" }] })

    result = @client.bookings.recordings("b1")

    assert_equal [{ id: "rec-1" }], result
  end

  def test_attendees_returns_scoped_attendees_resource
    assert_instance_of Caldotcom::Resources::Attendees, @client.bookings.attendees("b1")
  end

  def test_verification_returns_email_verification_resource
    assert_instance_of Caldotcom::Resources::EmailVerification, @client.bookings.verification
  end

  def recurring_booking
    Caldotcom::Types::Booking.from_h({ uid: "r1", recurringEventId: "rec-1" })
  end

  def seated_booking
    Caldotcom::Types::Booking.from_h({ uid: "s1", seatUid: "seat-1" })
  end

  def plain_booking
    Caldotcom::Types::Booking.from_h({ uid: "p1" })
  end

  def test_booking_predicates_reflect_raw_payload
    assert_predicate recurring_booking, :recurring?
    refute_predicate recurring_booking, :seated?
    assert_predicate seated_booking, :seated?
    refute_predicate plain_booking, :recurring?
    refute_predicate plain_booking, :seated?
  end
end
