# frozen_string_literal: true

require "faraday"
require "json"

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
    def execute(request)
      attempt = 0

      loop do
        faraday_response = perform(request)
        status = faraday_response.status
        body = parse_body(faraday_response.body)
        request_id = faraday_response.headers["x-request-id"]

        if status >= 400
          if retryable?(status) && attempt < configuration.max_retries
            attempt += 1
            sleep(backoff(attempt))
            next
          end

          raise error_for(status, body, request_id, faraday_response)
        end

        return Response.new(status: status, body: body, request_id: request_id)
      end
    rescue Faraday::TimeoutError => e
      raise TimeoutError, e.message
    rescue Faraday::ConnectionFailed => e
      raise ConnectionError, e.message
    end

    private

    attr_reader :configuration

    def retryable?(status)
      status == 429 || status >= 500
    end

    def backoff(attempt)
      0.5 * (2**(attempt - 1))
    end

    def error_for(status, body, request_id, faraday_response)
      klass = Caldotcom.error_class_for(status)
      if klass == RateLimitError
        klass.new(status: status, body: body, request_id: request_id,
                   retry_after: faraday_response.headers["retry-after"])
      else
        klass.new(status: status, body: body, request_id: request_id)
      end
    end

    def perform(request)
      case request.verb
      when :get then faraday.get(request.path, request.query, request_headers(request))
      when :delete then faraday.delete(request.path) { |req| req.params = request.query; req.headers.update(request_headers(request)) }
      when :post then faraday.post(request.path, encode(request.body), request_headers(request))
      when :patch then faraday.patch(request.path, encode(request.body), request_headers(request))
      when :put then faraday.put(request.path, encode(request.body), request_headers(request))
      else
        raise ArgumentError, "unsupported verb #{request.verb}"
      end
    end

    def encode(body)
      body.nil? ? nil : body.to_json
    end

    def request_headers(request)
      headers = { "Content-Type" => "application/json", "Accept" => "application/json" }
      headers["Authorization"] = "Bearer #{configuration.api_key}" if configuration.api_key
      headers["x-cal-secret-key"] = configuration.client_secret if configuration.client_secret?
      headers["x-cal-client-id"] = configuration.client_id if configuration.client_id
      version = request.headers[:api_version] || configuration.api_version
      headers["cal-api-version"] = version if version
      headers.merge(request.headers.reject { |k, _| k == :api_version })
    end

    def parse_body(raw_body)
      return nil if raw_body.nil? || raw_body == ""

      body = raw_body.is_a?(String) ? JSON.parse(raw_body) : raw_body
      deep_symbolize(body)
    rescue JSON::ParserError
      raw_body
    end

    def deep_symbolize(obj)
      case obj
      when Hash
        obj.each_with_object({}) { |(k, v), h| h[k.to_sym] = deep_symbolize(v) }
      when Array
        obj.map { |v| deep_symbolize(v) }
      else
        obj
      end
    end

    def faraday
      base = configuration.base_url.end_with?("/") ? configuration.base_url : "#{configuration.base_url}/"
      @faraday ||= Faraday.new(url: base) do |conn|
        conn.options.timeout = configuration.timeout
        conn.options.open_timeout = configuration.open_timeout
        conn.headers["User-Agent"] = configuration.user_agent
        conn.adapter Faraday.default_adapter
      end
    end
  end
end
