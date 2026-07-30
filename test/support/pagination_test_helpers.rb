# frozen_string_literal: true

module TestSupport
  # Shared, stateless helpers for the pagination test classes (split by
  # strategy to keep each class under Metrics/ClassLength). Each test class
  # still defines its own `setup` and owns its own `@fake`/`@client` ivars.
  module PaginationTestHelpers
    def install_faraday_stubs(client, stubs)
      faraday = Faraday.new { |c| c.adapter :test, stubs }
      client.connection.instance_variable_set(:@faraday, faraday)
    end

    def json_page_response(body)
      [200, { "Content-Type" => "application/json" }, body.to_json]
    end
  end
end
