# frozen_string_literal: true

module Caldotcom
  module Pagination
    # limit/offset pagination — one endpoint (GET /oauth-clients/{id}/users).
    class LimitOffset
      def self.first_params(user_params)
        user_params.dup
      end

      def self.next_params(prev_params, page_items, _envelope)
        limit = prev_params[:limit]
        return nil if limit && page_items.size < limit
        return nil if page_items.empty?

        prev_params.merge(offset: (prev_params[:offset] || 0) + page_items.size)
      end
    end
  end
end
