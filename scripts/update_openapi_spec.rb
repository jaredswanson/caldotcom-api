#!/usr/bin/env ruby
# frozen_string_literal: true

# Refreshes docs/openapi.json from the upstream Cal.com API v2 spec.
#
# Usage: ruby scripts/update_openapi_spec.rb

require "net/http"
require "uri"
require "fileutils"

SPEC_URL = "https://cal.com/docs/api-reference/v2/openapi.json"
DEST = File.expand_path("../docs/openapi.json", __dir__)

def fetch(url, redirects_left = 5)
  raise "too many redirects" if redirects_left.zero?

  response = http_get(url)
  handle_response(response, url, redirects_left)
end

def http_get(url)
  uri = URI.parse(url)
  Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https") { |http| http.get(uri.request_uri) }
end

def handle_response(response, url, redirects_left)
  return response.body if response.is_a?(Net::HTTPSuccess)
  return fetch(response["location"], redirects_left - 1) if response.is_a?(Net::HTTPRedirection)

  raise "GET #{url} failed: #{response.code} #{response.message}"
end

body = fetch(SPEC_URL)
FileUtils.mkdir_p(File.dirname(DEST))
File.write(DEST, body)
puts "Wrote #{DEST} (#{body.bytesize} bytes)"
