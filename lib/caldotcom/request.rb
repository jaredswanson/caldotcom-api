# frozen_string_literal: true

module Caldotcom
  # Value object describing one HTTP call. Built by Resources::Base's verb
  # helpers and executed by Connection. Carries no domain knowledge.
  Request = Data.define(:verb, :path, :query, :body, :headers) do
    def initialize(verb:, path:, query: {}, body: nil, headers: {})
      super
    end
  end
end
