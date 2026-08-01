# frozen_string_literal: true

module Caldotcom
  module Pagination
    # Lazy Enumerable facade shared by all three pagination strategies.
    # Constructing a Page performs no HTTP; #each fetches page 1 on first
    # iteration and subsequent pages on demand.
    class Page
      include Enumerable

      MAX_PAGES = 1000

      # Groups the caller-supplied request shape (path, params, and the
      # optional type/api_version) so Page#initialize stays under the
      # parameter-count limit.
      #
      # @param path [Scope, #to_s]
      # @param params [Hash] caller-supplied query params
      # @param type [Class, nil] a Types::* class with .from_h, or nil for raw hashes
      # @param api_version [String, nil]
      Query = Data.define(:path, :params, :type, :api_version)

      # @param connection [Connection]
      # @param strategy [Class] one of TakeSkip, LimitCursor, LimitOffset
      # @param query [Query]
      def initialize(connection:, strategy:, query:)
        @connection = connection
        @strategy = strategy
        @query = query
      end

      # Yields each item across all pages, fetching lazily.
      def each(&block)
        return enum_for(:each) unless block_given?

        each_page do |items|
          items.each(&block)
        end
      end

      # Yields each page's items as an Array.
      def each_page(&)
        return enum_for(:each_page) unless block_given?

        paginate(@strategy.first_params(@query.params), 1, &)
      end

      private

      def paginate(params, page_count, &block)
        raise Caldotcom::Error, "exceeded MAX_PAGES (#{MAX_PAGES})" if page_count > MAX_PAGES

        raw_items, envelope, items = fetch_page(params)
        block.call(items)
        return if (next_params = @strategy.next_params(params, raw_items, envelope)).nil?

        paginate(next_params, page_count + 1, &block)
      end

      def fetch_page(params)
        response = @connection.execute(build_request(params))
        response.check_envelope!
        raw_items = Array(response.data)
        items = @query.type ? raw_items.map { |raw| @query.type.from_h(raw) } : raw_items
        [raw_items, response.envelope, items]
      end

      def build_request(query_params)
        api_version = @query.api_version
        Request.new(verb: :get, path: @query.path.to_s, query: query_params,
                    headers: api_version ? { api_version: api_version } : {})
      end
    end
  end
end
