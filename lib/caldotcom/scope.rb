# frozen_string_literal: true

module Caldotcom
  # A path prefix threaded through resource classes so they can be mounted
  # at different points in the URL tree without knowing where they live.
  #
  # @example
  #   scope = Scope.new("/v2/organizations/9")
  #   scope / "teams" / 3 #=> Scope("/v2/organizations/9/teams/3")
  Scope = Data.define(:prefix) do
    def /(other)
      Scope.new("#{prefix}/#{other}")
    end

    def to_s
      prefix
    end
  end
end
