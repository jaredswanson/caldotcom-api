# frozen_string_literal: true

require 'faraday'
require 'json'

module TestSupport
  # Fake HTTP adapter for contract tests.
  #
  # Caldotcom::Connection does its own JSON encoding/decoding (it does not
  # use Faraday's :json request/response middleware), so this adapter is
  # plain — it just serves canned {status,data} envelopes and records every
  # request env so tests can assert on verb, path, query, body, and headers.
  #
  # @example
  #   fake = TestSupport::FakeAdapter.new
  #   fake.stub_get("/v2/event-types", { status: "success", data: [{ id: 1 }] })
  #   client = client_with_fake_adapter(fake)
  #   client.event_types.list.first
  #   fake.last_request.request_headers["cal-api-version"] # => nil or a version string
  #
  # Immutable snapshot of a captured request. Faraday's test adapter reuses
  # the same Env object for both the outgoing request and the incoming
  # response, mutating `env.body` in place — so FakeAdapter captures a copy
  # of the fields that matter at request time, before that mutation happens.
  CapturedRequest = Struct.new(:http_method, :url, :params, :body, :request_headers)

  class FakeAdapter
    attr_reader :requests

    def initialize
      @stubs = Faraday::Adapter::Test::Stubs.new
      @requests = []
    end

    def stub_get(path, response_body, status: 200, headers: {})
      register(:get, path, response_body, status: status, headers: headers)
    end

    def stub_post(path, response_body, status: 201, headers: {})
      register(:post, path, response_body, status: status, headers: headers)
    end

    def stub_put(path, response_body, status: 200, headers: {})
      register(:put, path, response_body, status: status, headers: headers)
    end

    def stub_patch(path, response_body, status: 200, headers: {})
      register(:patch, path, response_body, status: status, headers: headers)
    end

    def stub_delete(path, response_body = nil, status: 204, headers: {})
      register(:delete, path, response_body, status: status, headers: headers)
    end

    # @param method [Symbol] :get, :post, :patch, :put, :delete
    # @param path [String]
    # @param status [Integer]
    # @param error_body [Hash, nil] defaults to a Cal.com-shaped error envelope
    def stub_error(method, path, status:, error_body: nil)
      body = error_body || { status: 'error', error: { code: 'ERROR', message: 'boom' } }
      register(method, path, body, status: status, headers: {})
    end

    # The most recently captured Faraday::Env, or nil if nothing was sent yet.
    def last_request
      @requests.last
    end

    def faraday
      @faraday ||= Faraday.new do |conn|
        conn.adapter :test, @stubs
      end
    end

    private

    def capture_request(env)
      @requests << CapturedRequest.new(env.method, env.url.dup, env.params.dup, env.body.dup, env.request_headers.dup)
    end

    def build_response(response_body, status, headers)
      body = response_body.nil? ? '' : response_body.to_json
      [status, default_headers.merge(headers), body]
    end

    def register(method, path, response_body, **options)
      @stubs.send(method, path) do |env|
        capture_request(env)
        build_response(response_body, options[:status], options[:headers])
      end
    end

    def default_headers
      { 'Content-Type' => 'application/json' }
    end
  end
end
