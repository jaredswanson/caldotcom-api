# frozen_string_literal: true

module Caldotcom
  module Pagination
    # take/skip pagination — the most common shape (41 endpoints). Caller
    # supplies `take`; the gem clamps it to PAGE_SIZE_CAP and never invents
    # a default when the caller omits it, letting the server apply its own.
    class TakeSkip
      PAGE_SIZE_CAP = 250

      def self.first_params(user_params)
        params = user_params.dup
        params[:take] = [params[:take], PAGE_SIZE_CAP].min if params[:take]
        params
      end

      def self.next_params(prev_params, page_items, _envelope)
        return nil if stop?(prev_params, page_items)

        prev_params.merge(skip: (prev_params[:skip] || 0) + page_items.size)
      end

      def self.stop?(prev_params, page_items)
        take = prev_params[:take]
        return true if take && page_items.size < take

        page_items.empty?
      end
    end
  end
end
