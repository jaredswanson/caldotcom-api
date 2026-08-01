# frozen_string_literal: true

module Caldotcom
  # Wraps a raw HTTP response and performs envelope unwrapping.
  #
  # Cal.com wraps most bodies as `{ "status" => "success" | "error", "data" => ... }`,
  # occasionally with a third top-level `pagination` key. A handful of operations
  # have no envelope, an empty body, or a non-JSON body at all.
  class Response
    attr_reader :status, :body, :request_id

    # @param status [Integer] HTTP status code
    # @param body [Hash, Array, String, nil] parsed (symbol-keyed) or raw body
    # @param request_id [String, nil]
    def initialize(status:, body:, request_id: nil)
      @status = status
      @body = body
      @request_id = request_id
    end

    # @return [Hash, Array, nil] the full parsed body, envelope and all.
    def envelope
      body
    end

    # @return [Object] `body[:data]` when the body is an enveloped Hash,
    #   otherwise the body as-is. `nil` for empty bodies.
    def data
      return nil if body.nil?
      return body[:data] if body.is_a?(Hash) && body.key?(:status)

      body
    end

    # Raises ResponseError if the envelope reports an application-level
    # error even though the HTTP status was 2xx.
    def check_envelope!
      return unless body.is_a?(Hash) && body[:status] == 'error'

      raise ResponseError.new(body: body)
    end
  end
end
