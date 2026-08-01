# frozen_string_literal: true

module Caldotcom
  module Resources
    # Mounted at /v2/auth/oauth2
    class Auth < Base
      def client(client_id)
        unwrap(get_json(scope / 'client' / client_id))
      end

      def token(**body)
        to_type(Types::Tokens, unwrap(post_json(scope / 'token', body)))
      end
    end
  end
end
