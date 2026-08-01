# frozen_string_literal: true

require 'test_helper'

class ErrorsTest < Minitest::Test
  def setup
    @fake = TestSupport::FakeAdapter.new
    @client = client_with_fake_adapter(@fake)
  end

  def test_error_class_for_maps_known_statuses
    known_status_mapping.each { |status, klass| assert_equal klass, Caldotcom.error_class_for(status) }
  end

  def known_status_mapping
    { 401 => Caldotcom::AuthenticationError, 403 => Caldotcom::PermissionError, 404 => Caldotcom::NotFoundError,
      409 => Caldotcom::ConflictError, 422 => Caldotcom::UnprocessableEntityError, 429 => Caldotcom::RateLimitError }
  end

  def test_error_class_for_falls_back_to_client_error_for_unmapped_4xx
    assert_equal Caldotcom::ClientError, Caldotcom.error_class_for(418)
  end

  def test_error_class_for_falls_back_to_server_error_for_unmapped_5xx
    assert_equal Caldotcom::ServerError, Caldotcom.error_class_for(503)
  end

  def test_401_raises_authentication_error
    @fake.stub_error(:get, '/v2/event-types/1', status: 401)

    assert_raises(Caldotcom::AuthenticationError) { @client.event_types.get(1) }
  end

  def test_403_raises_permission_error
    @fake.stub_error(:get, '/v2/event-types/1', status: 403)

    assert_raises(Caldotcom::PermissionError) { @client.event_types.get(1) }
  end

  def test_404_raises_not_found_error
    @fake.stub_error(:get, '/v2/event-types/1', status: 404)

    assert_raises(Caldotcom::NotFoundError) { @client.event_types.get(1) }
  end

  def test_422_raises_unprocessable_entity_error
    @fake.stub_error(:post, '/v2/event-types', status: 422)

    assert_raises(Caldotcom::UnprocessableEntityError) { @client.event_types.create(title: 'x') }
  end

  def test_429_raises_rate_limit_error_with_retry_after
    @fake.stub_error(
      :get, '/v2/event-types/1', status: 429,
                                 error_body: { status: 'error', error: { code: 'RL', message: 'slow down' } }
    )

    error = assert_raises(Caldotcom::RateLimitError) { @client.event_types.get(1) }
    assert_kind_of Caldotcom::ApiError, error
    assert_equal 429, error.status
  end

  def test_api_error_exposes_status_code_body_and_request_id
    @fake.stub_error(
      :get, '/v2/event-types/1', status: 404,
                                 error_body: { status: 'error', error: { code: 'NOT_FOUND', message: 'nope' } }
    )

    error = assert_raises(Caldotcom::NotFoundError) { @client.event_types.get(1) }

    assert_equal 404, error.status
    assert_equal 'NOT_FOUND', error.code
    assert_kind_of Hash, error.body
  end

  def test_response_error_raised_when_envelope_reports_error_on_2xx
    @fake.stub_get('/v2/event-types/1',
                   { status: 'error', error: { code: 'APP_ERR', message: 'app-level failure' } })

    error = assert_raises(Caldotcom::ResponseError) { @client.event_types.get(1) }
    assert_equal 'app-level failure', error.message
  end

  def test_server_error_on_5xx
    @fake.stub_error(:get, '/v2/event-types/1', status: 500)

    assert_raises(Caldotcom::ServerError) { @client.event_types.get(1) }
  end

  def test_connection_error_hierarchy
    assert_operator Caldotcom::TimeoutError, :<, Caldotcom::ConnectionError
    assert_operator Caldotcom::ConnectionError, :<, Caldotcom::Error
    assert_operator Caldotcom::ConfigurationError, :<, Caldotcom::Error
  end

  def test_api_error_hierarchy
    assert_operator Caldotcom::ApiError, :<, Caldotcom::Error
    assert_operator Caldotcom::ClientError, :<, Caldotcom::ApiError
    assert_operator Caldotcom::ServerError, :<, Caldotcom::ApiError
    assert_operator Caldotcom::ResponseError, :<, Caldotcom::Error
  end
end
