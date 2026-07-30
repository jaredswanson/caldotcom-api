# frozen_string_literal: true

module Caldotcom
  # Base class for everything the gem raises.
  class Error < StandardError; end

  # Missing/blank api_key, bad base_url, or a required OAuth-client credential
  # (client_secret) missing at accessor-construction time.
  class ConfigurationError < Error; end

  # Socket, DNS, TLS-level failures. No response was received.
  class ConnectionError < Error; end

  # ConnectionError raised specifically for a request timeout.
  class TimeoutError < ConnectionError; end

  # A response was received. Carries status, body, and request_id.
  class ApiError < Error
    attr_reader :status, :code, :body, :request_id

    def initialize(status:, body: nil, request_id: nil, message: nil)
      @status = status
      @body = body
      @code = body.is_a?(Hash) ? body.dig(:error, :code) : nil
      @request_id = request_id
      super(message || "HTTP #{status}#{@code ? " (#{@code})" : ""}")
    end
  end

  # 4xx
  class ClientError < ApiError; end

  # 401
  class AuthenticationError < ClientError; end

  # 403
  class PermissionError < ClientError; end

  # 404
  class NotFoundError < ClientError; end

  # 409
  class ConflictError < ClientError; end

  # 422
  class UnprocessableEntityError < ClientError; end

  # 429 — exposes #retry_after
  class RateLimitError < ClientError
    attr_reader :retry_after

    def initialize(status:, body: nil, request_id: nil, message: nil, retry_after: nil)
      @retry_after = retry_after
      super(status: status, body: body, request_id: request_id, message: message)
    end
  end

  # 5xx
  class ServerError < ApiError; end

  # Envelope said status: "error" on a 2xx response.
  class ResponseError < Error
    attr_reader :body

    def initialize(body:, message: nil)
      @body = body
      super(message || body.dig(:error, :message) || "Cal.com reported an application error")
    end
  end

  # Maps an HTTP status code to the most specific ApiError subclass.
  # Unmapped 4xx/5xx fall back to ClientError/ServerError.
  STATUS_ERROR_CLASSES = {
    401 => AuthenticationError,
    403 => PermissionError,
    404 => NotFoundError,
    409 => ConflictError,
    422 => UnprocessableEntityError,
    429 => RateLimitError
  }.freeze

  # @return [Class] the ApiError subclass for the given HTTP status.
  def self.error_class_for(status)
    STATUS_ERROR_CLASSES.fetch(status) do
      case status
      when 400..499 then ClientError
      when 500..599 then ServerError
      else ApiError
      end
    end
  end
end
