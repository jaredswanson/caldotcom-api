# frozen_string_literal: true

module Caldotcom
  module Pagination
    # limit/offset pagination — one endpoint (GET /oauth-clients/{id}/users).
    class LimitOffset
      def self.first_params(user_params)
        user_params.dup
      end

      def self.next_params(prev_params, page_items, _envelope)
        return nil if stop?(prev_params, page_items)

        prev_params.merge(offset: (prev_params[:offset] || 0) + page_items.size)
      end

      def self.stop?(prev_params, page_items)
        limit = prev_params[:limit]
        return true if limit && page_items.size < limit

        page_items.empty?
      end
    end
  end
end
