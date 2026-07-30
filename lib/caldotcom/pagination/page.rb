# frozen_string_literal: true

module Caldotcom
  module Pagination
    # Lazy Enumerable facade shared by all three pagination strategies.
    # Constructing a Page performs no HTTP; #each fetches page 1 on first
    # iteration and subsequent pages on demand.
    class Page
      include Enumerable

      MAX_PAGES = 1000

      # @param connection [Connection]
      # @param path [Scope, #to_s]
      # @param params [Hash] caller-supplied query params
      # @param strategy [Class] one of TakeSkip, LimitCursor, LimitOffset
      # @param type [Class, nil] a Types::* class with .from_h, or nil for raw hashes
      # @param api_version [String, nil]
      def initialize(connection:, path:, params:, strategy:, type: nil, api_version: nil)
        @connection = connection
        @path = path
        @params = params
        @strategy = strategy
        @type = type
        @api_version = api_version
      end

      # Yields each item across all pages, fetching lazily.
      def each
        return enum_for(:each) unless block_given?

        each_page do |items|
          items.each { |item| yield item }
        end
      end

      # Yields each page's items as an Array.
      def each_page
        return enum_for(:each_page) unless block_given?

        params = @strategy.first_params(@params)
        page_count = 0

        loop do
          page_count += 1
          raise Caldotcom::Error, "exceeded MAX_PAGES (#{MAX_PAGES})" if page_count > MAX_PAGES

          response = @connection.execute(
            Request.new(verb: :get, path: @path.to_s, query: params,
                        headers: @api_version ? { api_version: @api_version } : {})
          )
          response.check_envelope!

          raw_items = Array(response.data)
          items = @type ? raw_items.map { |raw| @type.from_h(raw) } : raw_items

          yield items

          next_params = @strategy.next_params(params, raw_items, response.envelope)
          break if next_params.nil?

          params = next_params
        end
      end
    end
  end
end
