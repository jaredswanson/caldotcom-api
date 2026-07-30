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
        return nil if pagination.nil?
        return nil if pagination[:hasMore] == false
        return nil if pagination[:nextCursor].nil?

        prev_params.merge(cursor: pagination[:nextCursor])
      end
    end
  end
end
