# frozen_string_literal: true

module Caldotcom
  module Resources
    # Base class for every resource and scope class. Knows paths (via the
    # injected Scope) and how to call the five HTTP verbs; knows nothing
    # about sockets (Connection) or field mapping (Types).
    class Base
      attr_reader :connection, :scope

      # @param connection [Connection]
      # @param scope [Scope, String]
      def initialize(connection, scope)
        @connection = connection
        @scope = scope.is_a?(Scope) ? scope : Scope.new(scope.to_s)
      end

      protected

      def get_json(path, params = {}, api_version: nil)
        run(:get, path, query: params, api_version: api_version)
      end

      def post_json(path, body = {}, api_version: nil)
        run(:post, path, body: body, api_version: api_version)
      end

      def patch_json(path, body = {}, api_version: nil)
        run(:patch, path, body: body, api_version: api_version)
      end

      def put_json(path, body = {}, api_version: nil)
        run(:put, path, body: body, api_version: api_version)
      end

      def delete_json(path, params = {}, api_version: nil)
        run(:delete, path, query: params, api_version: api_version)
      end

      # Unwraps the envelope and returns `data`, checking for an
      # application-level error reported inside a 2xx envelope.
      def unwrap(response)
        response.check_envelope!
        response.data
      end

      # Returns Response#body as-is, skipping envelope checks — for
      # redirect/callback endpoints that don't use the {status,data} shape.
      def raw(response)
        response.body
      end

      # Wraps a single Hash into a typed instance, or returns nil.
      def to_type(type_class, hash)
        return nil if hash.nil?

        type_class.from_h(hash)
      end

      # Wraps an Array of Hashes into typed instances.
      def to_types(type_class, array)
        Array(array).map { |hash| type_class.from_h(hash) }
      end

      def paginate(strategy, path, params, type: nil, api_version: nil)
        Pagination::Page.new(
          connection: connection, path: path, params: params,
          strategy: strategy_class(strategy), type: type, api_version: api_version
        )
      end

      private

      def run(verb, path, query: {}, body: nil, api_version: nil)
        headers = api_version ? { api_version: api_version } : {}
        connection.execute(Request.new(
                              verb: verb, path: path.to_s,
                              query: KeyTransform.camelize(query),
                              body: KeyTransform.camelize(body),
                              headers: headers
                            ))
      end

      def strategy_class(name)
        {
          take_skip: Pagination::TakeSkip,
          limit_cursor: Pagination::LimitCursor,
          limit_offset: Pagination::LimitOffset
        }.fetch(name)
      end
    end
  end
end
