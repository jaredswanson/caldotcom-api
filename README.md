# caldotcom-api

A Ruby client for the [Cal.com API v2](https://cal.com/docs/api-reference/v2/introduction),
covering all 209 documented operations across bookings, event types, schedules,
teams, organizations, and more.

## Installation

Add to your Gemfile:

```ruby
gem "caldotcom-api"
```

Or install directly:

```sh
gem install caldotcom-api
```

## Quick start

```ruby
require "caldotcom"

client = Caldotcom::Client.new(api_key: ENV["CAL_API_KEY"])

client.bookings.list(status: "upcoming").first(10)
client.event_types.list
client.me.get
```

## Auth setup

Configure globally (once, e.g. in an initializer):

```ruby
Caldotcom.configure do |c|
  c.api_key       = ENV["CAL_API_KEY"]     # required, "cal_"-prefixed
  c.base_url      = "https://api.cal.com"  # default
  c.client_id     = ENV["CAL_CLIENT_ID"]   # optional, OAuth-client auth
  c.client_secret = ENV["CAL_SECRET_KEY"]  # optional, sent as x-cal-secret-key
  c.api_version   = nil                    # optional global pin — see below
  c.timeout       = 30
  c.open_timeout  = 10
  c.max_retries   = 2                      # 429 + 5xx only, exponential backoff
end

client = Caldotcom::Client.new           # uses the global configuration
```

Or per-instance, overriding (or bypassing) the global configuration:

```ruby
client = Caldotcom::Client.new(api_key: "cal_...")
```

`client_id` / `client_secret` are optional. Most operations don't need them.
A handful of operations — managed-user and webhook management under
`client.oauth_clients`, and `client.oauth.refresh` — genuinely require
`client_secret`. Those accessors raise `Caldotcom::ConfigurationError`
immediately if it's missing, rather than failing with a 401 several calls
later.

### `cal-api-version`

Cal.com's `cal-api-version` header takes different values depending on which
operation you're calling — this gem sends the correct value automatically,
per operation. `config.api_version` is a global override for pinning one
version everywhere (useful when debugging a migration, a footgun otherwise).
There's also a per-call escape hatch:

```ruby
client.bookings.list(api_version: "2024-08-13")
```

## Pagination

Every `list` method returns a lazy `Caldotcom::Pagination::Page`, which
includes `Enumerable`. Constructing it performs no HTTP call.

```ruby
client.bookings.list(status: "upcoming")            # => Page, no HTTP yet
client.bookings.list(status: "upcoming").first(10)   # up to 2 HTTP calls
client.bookings.list.each_page { |page| ... }        # page-at-a-time
client.bookings.list.to_a                            # materialize everything
```

Internally, three different pagination shapes exist in the Cal.com API
(`take`/`skip`, `limit`/`cursor`, `limit`/`offset`); each `list` method picks
the correct one and callers never need to know which.

## Error handling

```ruby
begin
  client.bookings.get("nonexistent-uid")
rescue Caldotcom::NotFoundError => e
  # e.status, e.code, e.body, e.request_id
rescue Caldotcom::RateLimitError => e
  sleep(e.retry_after.to_i)
  retry
rescue Caldotcom::ApiError => e
  # any other 4xx/5xx
rescue Caldotcom::ConnectionError => e
  # socket/DNS/TLS failure, or Caldotcom::TimeoutError
rescue Caldotcom::ConfigurationError => e
  # missing api_key, or a required client_secret
end
```

Full hierarchy:

```
Caldotcom::Error
├── ConfigurationError
├── ConnectionError
│   └── TimeoutError
├── ApiError
│   ├── ClientError
│   │   ├── AuthenticationError        # 401
│   │   ├── PermissionError            # 403
│   │   ├── NotFoundError              # 404
│   │   ├── ConflictError              # 409
│   │   ├── UnprocessableEntityError   # 422
│   │   └── RateLimitError             # 429
│   └── ServerError                    # 5xx
└── ResponseError                      # envelope reported status: "error" on a 2xx
```

## Resource overview

Root accessors on `Client`:

```ruby
client.me
client.bookings
client.event_types
client.schedules
client.slots
client.calendars
client.selected_calendars
client.destination_calendars
client.conferencing
client.webhooks
client.oauth_clients
client.oauth
client.auth
client.insights
client.stripe
client.credits
client.notifications
client.verified_resources
client.routing_forms
client.api_keys

client.teams              # collection: list, create, ...
client.teams(42)          # scoped: get, update, event_types, memberships, ...
client.organizations(9)   # scoped, id required — no bare /v2/organizations
```

Nested navigation composes cleanly because sub-resources are constructed with
an injected path scope rather than hard-coded paths:

```ruby
client.event_types.list
client.teams(3).event_types.list
client.organizations(9).teams(3).event_types.list
client.organizations(9).teams(3).event_types.private_links(77).list
client.organizations(9).users(41).schedules.list
```

Every output type (`Types::Booking`, `Types::Team`, `Types::EventType`, ...)
carries a `#raw` attribute with the untouched response hash, so a field the
gem hasn't caught up to yet is always reachable.

See `docs/design.md` for the full architecture writeup.

## Development

```sh
bundle install
bundle exec rake test
```

To refresh the vendored OpenAPI spec:

```sh
ruby scripts/update_openapi_spec.rb
```
