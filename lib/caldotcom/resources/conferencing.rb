# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mounted at /v2/conferencing and /v2/teams/{id}/conferencing.
    class Conferencing < Base
      def list
        to_types(Types::ConferencingApp, unwrap(get_json(scope)))
      end

      def connect(app)
        raw(post_json(scope / app / 'connect', {}))
      end

      def disconnect(app)
        unwrap(delete_json(scope / app / 'disconnect'))
      end

      def auth_url(app)
        raw(get_json(scope / app / 'oauth' / 'auth-url'))
      end

      def oauth_callback(app, **params)
        raw(get_json(scope / app / 'oauth' / 'callback', params))
      end

      def make_default(app)
        unwrap(post_json(scope / app / 'default', {}))
      end

      def default
        to_type(Types::ConferencingApp, unwrap(get_json(scope / 'default')))
      end
    end
  end
end
