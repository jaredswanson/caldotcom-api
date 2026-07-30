# frozen_string_literal: true

module Caldotcom
  module Pagination
    # limit/cursor pagination (7 endpoints, e.g. GET /v2/bookings). The
    # envelope carries a `pagination` key alongside `status` and `data`;
    # `hasMore` is the authoritative continuation signal, `nextCursor` is
    # read second.
    class LimitCursor
      def self.first_params(user_params)
        user_params.dup
      end

      def self.next_params(prev_params, _page_items, envelope)
        pagination = envelope.is_a?(Hash) ? envelope[:pagination] : nil
        return nil unless continues?(pagination)

        prev_params.merge(cursor: pagination[:nextCursor])
      end

      def self.continues?(pagination)
        return false if pagination.nil?
        return false if pagination[:hasMore] == false

        !pagination[:nextCursor].nil?
      end
    end
  end
end
