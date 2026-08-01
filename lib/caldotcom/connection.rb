# frozen_string_literal: true

require 'faraday'
require 'json'

module Caldotcom
  # HTTP transport. Knows Faraday, headers, retries, and timeouts. Knows
  # nothing about Cal.com resources, paths, or envelopes beyond parsing JSON.
  class Connection
    def initialize(configuration)
      @configuration = configuration
    end

    # Executes a Request and returns a Response. Raises Caldotcom::ApiError
    # subclasses for 4xx/5xx, and Caldotcom::ConnectionError for transport
    # failures.
    #
    # @param request [Request]
    # @return [Response]
    def execute(request, attempt = 0)
      response = attempt_request(request, attempt)
      response || execute(request, attempt + 1)
    end

    private

    attr_reader :configuration

    def attempt_request(request, attempt)
      faraday_response = with_transport_errors { RequestDispatch.new(request, faraday, configuration).call }
      status = faraday_response.status
      if status < 400
        return Response.new(status: status, body: parse_body(faraday_response.body),
                            request_id: faraday_response.headers['x-request-id'])
      end
      return nil if retry_delay?(status, attempt)

      raise error_for(faraday_response)
    end

    def with_transport_errors
      yield
    rescue Faraday::TimeoutError => e
      raise TimeoutError, e.message
    rescue Faraday::ConnectionFailed => e
      raise ConnectionError, e.message
    end

    def retryable?(status)
      status == 429 || status >= 500
    end

    def retry_delay?(status, attempt)
      return false unless retryable?(status) && attempt < configuration.max_retries

      sleep(backoff(attempt + 1))
      true
    end

    def backoff(retry_count)
      0.5 * (2**(retry_count - 1))
    end

    def error_for(faraday_response)
      klass = Caldotcom.error_class_for(faraday_response.status)
      klass.new(**error_attributes(klass, faraday_response))
    end

    def error_attributes(klass, faraday_response)
      attrs = { status: faraday_response.status, body: parse_body(faraday_response.body),
                request_id: faraday_response.headers['x-request-id'] }
      return attrs unless klass == RateLimitError

      attrs.merge(retry_after: faraday_response.headers['retry-after'])
    end

    def parse_body(raw_body)
      return nil if raw_body.nil? || raw_body == ''

      deep_symbolize(parsed_json(raw_body))
    end

    def parsed_json(raw_body)
      raw_body.is_a?(String) ? JSON.parse(raw_body) : raw_body
    rescue JSON::ParserError
      raw_body
    end

    def deep_symbolize(obj)
      return symbolize_hash(obj) if obj.is_a?(Hash)
      return obj.map { |v| deep_symbolize(v) } if obj.is_a?(Array)

      obj
    end

    def symbolize_hash(hash)
      hash.each_with_object({}) { |(k, v), h| h[k.to_sym] = deep_symbolize(v) }
    end

    def faraday
      @faraday ||= Faraday.new(url: normalized_base_url) { |conn| configure_faraday(conn) }
    end

    def normalized_base_url
      configuration.base_url.end_with?('/') ? configuration.base_url : "#{configuration.base_url}/"
    end

    def configure_faraday(conn)
      conn.options.timeout = configuration.timeout
      conn.options.open_timeout = configuration.open_timeout
      conn.headers['User-Agent'] = configuration.user_agent
      conn.adapter Faraday.default_adapter
    end
  end
end
