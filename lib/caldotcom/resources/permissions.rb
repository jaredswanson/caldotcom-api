# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mounted under /roles/{roleId}/permissions. Implements the
    # "permissions triad" naming rule from docs/design.md §3.
    class Permissions < Base
      def list
        to_types(Types::Permission, unwrap(get_json(scope)))
      end

      def add(permissions:)
        unwrap(post_json(scope, { permissions: permissions }))
      end

      def replace(permissions:)
        unwrap(put_json(scope, { permissions: permissions }))
      end

      # DELETE .../permissions has no response schema (§5 rule 3).
      def remove(permissions:)
        raw(delete_json(scope, { permissions: permissions }))
      end

      def remove_one(permission)
        unwrap(delete_json(scope / permission))
      end
    end
  end
end
