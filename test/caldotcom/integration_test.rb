# frozen_string_literal: true

require 'test_helper'

# Minimal, deliberately-skipped integration stub. Contract tests (fake
# adapter) cover request/response shape; these would exercise the real
# Cal.com API and are only meaningful with live credentials.
class IntegrationTest < Minitest::Test
  def setup
    skip 'requires live credentials' unless ENV['CAL_API_KEY']
    @client = Caldotcom::Client.new(api_key: ENV.fetch('CAL_API_KEY'))
  end

  def test_me_get_against_live_api
    result = @client.me.get

    assert_kind_of Caldotcom::Types::User, result
  end

  def test_bookings_list_against_live_api
    result = @client.bookings.list.first(1)

    assert_kind_of Array, result
  end
end
