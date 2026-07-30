# frozen_string_literal: true

require "test_helper"

class KeyTransformTest < Minitest::Test
  def test_camelizes_simple_snake_case_symbol_keys
    result = Caldotcom::KeyTransform.camelize(event_type_id: 5, start_time: "x")

    assert_equal({ "eventTypeId" => 5, "startTime" => "x" }, result)
  end

  def test_camelizes_snake_case_string_keys
    result = Caldotcom::KeyTransform.camelize("event_type_id" => 5)

    assert_equal({ "eventTypeId" => 5 }, result)
  end

  def test_leaves_already_camel_keys_untouched
    result = Caldotcom::KeyTransform.camelize(eventTypeId: 5, id: 1)

    assert_equal({ "eventTypeId" => 5, "id" => 1 }, result)
  end

  def test_leaves_keys_without_underscores_untouched
    result = Caldotcom::KeyTransform.camelize(uid: "abc")

    assert_equal({ "uid" => "abc" }, result)
  end

  def test_recurses_into_nested_hashes
    result = Caldotcom::KeyTransform.camelize(
      event_type: { seats_per_time_slot: 2, location: { link_type: "video" } }
    )

    assert_equal(
      { "eventType" => { "seatsPerTimeSlot" => 2, "location" => { "linkType" => "video" } } },
      result
    )
  end

  def test_recurses_into_arrays_of_hashes
    result = Caldotcom::KeyTransform.camelize(
      attendees: [{ email_address: "a@x.com" }, { email_address: "b@x.com" }]
    )

    assert_equal(
      { "attendees" => [{ "emailAddress" => "a@x.com" }, { "emailAddress" => "b@x.com" }] },
      result
    )
  end

  def test_recurses_into_arrays_of_arrays
    result = Caldotcom::KeyTransform.camelize(
      groups: [[{ user_id: 1 }], [{ user_id: 2 }]]
    )

    assert_equal({ "groups" => [[{ "userId" => 1 }], [{ "userId" => 2 }]] }, result)
  end

  def test_passes_through_non_hash_non_array_values
    assert_nil Caldotcom::KeyTransform.camelize(nil)
    assert_equal "plain", Caldotcom::KeyTransform.camelize("plain")
    assert_equal 5, Caldotcom::KeyTransform.camelize(5)
  end

  def test_passes_through_empty_hash
    assert_equal({}, Caldotcom::KeyTransform.camelize({}))
  end
end
