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
        take = prev_params[:take]
        return nil if take && page_items.size < take
        return nil if page_items.empty?

        prev_params.merge(skip: (prev_params[:skip] || 0) + page_items.size)
      end
    end
  end
end
