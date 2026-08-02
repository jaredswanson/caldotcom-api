# caldotcom-api — Gem Design

Design for a Ruby wrapper covering the full Cal.com API v2: 209 endpoints, 22 resource
families, 593 schemas.

All decisions here are firm. Where this document contradicts `docs/spec-analysis.md`, this
document is correct — the contradictions were re-derived directly from `docs/openapi.json`
and are called out explicitly in "Corrections to prior analysis" at the end.

---

## 1. Namespace and module layout

**Namespace: `Caldotcom`.**

Reason: the gem is named `caldotcom-api`, so the conventional Zeitwerk/rubygems inflection
maps `lib/caldotcom/api/...` to `Caldotcom::Api`. `CalDotCom` would require a custom
inflector entry in every autoloader and in the gemspec's require path. One line of
convention beats one line of configuration.

Top-level constant is `Caldotcom`. The gem does **not** nest under `Caldotcom::Api` — the
gem name suffix describes the package, not the object graph.

```
lib/caldotcom.rb                       # entrypoint, requires the tree
lib/caldotcom/version.rb
lib/caldotcom/configuration.rb         # Configuration (Data.define)
lib/caldotcom/client.rb                # Client — resource accessors only
lib/caldotcom/connection.rb            # HTTP transport (Net::HTTP), no domain knowledge
lib/caldotcom/request.rb               # Request value object (verb, path, query, body, headers)
lib/caldotcom/request_dispatch.rb      # RequestDispatch — verb dispatch + header application for one request
lib/caldotcom/response.rb              # Envelope unwrapping + status dispatch
lib/caldotcom/errors.rb                # Error hierarchy
lib/caldotcom/scope.rb                 # Path scope value object (see §2)
lib/caldotcom/api_version.rb           # Per-operation cal-api-version constants
lib/caldotcom/pagination/
    page.rb                            # Enumerable facade returned by #auto_paging
    take_skip.rb                       # strategy
    limit_cursor.rb                    # strategy
    limit_offset.rb                    # strategy
lib/caldotcom/resources/
    base.rb                            # Resources::Base — 5 protected verb helpers
    bookings.rb  teams.rb  organizations.rb  event_types.rb  ...   (one file per collection)
lib/caldotcom/types/
    booking.rb  team.rb  event_type.rb  ...                        (Data.define output types)
```

### Client

`Client` is a thin façade. It holds a `Configuration` and a `Connection`, and exposes one
memoised accessor per **root** resource. It contains no HTTP logic and no path strings.

```ruby
client = Caldotcom::Client.new(api_key: ENV["CAL_API_KEY"])

client.me                 # Resources::Me
client.bookings           # Resources::Bookings
client.event_types        # Resources::EventTypes
client.schedules
client.slots
client.calendars
client.selected_calendars
client.destination_calendars
client.conferencing
client.webhooks
client.oauth_clients
client.oauth                    # managed-user token refresh
client.auth                     # /v2/auth/oauth2/*
client.insights
client.stripe
client.credits
client.notifications
client.verified_resources
client.routing_forms
client.api_keys

client.teams(team_id)           # scoped — see §2
client.organizations(org_id)    # scoped, id REQUIRED — see §2
```

Note: `client.organizations` takes a **required** id. There is no bare `GET /v2/organizations`
or `POST /v2/organizations` in the spec — verified, the path set is empty. All 143
organization operations begin `/v2/organizations/{orgId}/...`. The `Resources::Organizations`
*collection* class therefore exists only for the managed-org mount
(`/v2/organizations/{orgId}/organizations`), never at root.

Root accessors that take no argument are memoised. Scoped accessors (`teams(id)`,
`organizations(id)`) construct a fresh object per call — they carry an id, so memoising them
would be a cache keyed on an argument, which is a bug waiting to happen.

Collection-level operations on a scoped family live on a no-argument sibling:
`client.teams_collection` is rejected as ugly; instead `client.teams` with no argument
returns the **collection** and `client.teams(id)` returns the **scoped member**. One
accessor, arity-dependent:

```ruby
client.teams.list                 # GET /v2/teams
client.teams.create(name: "Ops")  # POST /v2/teams
client.teams(42).get              # GET /v2/teams/42
client.teams(42).event_types.list # GET /v2/teams/42/event-types
```

Implemented as `def teams(id = nil) = id ? TeamScope.new(...) : Resources::Teams.new(...)`.
Two classes, one accessor. **This arity overload applies to `teams` only** — at root and
under an org scope. `organizations` does not overload, because it has no root collection
endpoint.

---

## 2. Nesting: scoped sub-resource objects

### The constraint that decides it

The same sub-resources appear under two or three different path prefixes:

| Sub-resource | Appears under |
|---|---|
| event-types | `/teams/{teamId}`, `/organizations/{orgId}/teams/{teamId}`, `/v2/event-types` |
| memberships | `/teams/{teamId}`, `/organizations/{orgId}`, `/organizations/{orgId}/teams/{teamId}` |
| roles + permissions | `/organizations/{orgId}`, `/organizations/{orgId}/teams/{teamId}` |
| routing-forms | `/organizations/{orgId}`, `/organizations/{orgId}/teams/{teamId}` |
| verified-resources | `/teams/{teamId}`, `/organizations/{orgId}/teams/{teamId}`, `/v2/verified-resources` |
| schedules | `/v2/schedules`, `/organizations/{orgId}/users/{userId}`, `/teams/{teamId}` |
| ooo | `/me`, `/teams/{teamId}/users/{userId}`, `/organizations/{orgId}/users/{userId}` |
| workflows | `/organizations/{orgId}/teams/{teamId}` |
| bookings (read surface only — see note) | `/v2/bookings`, `/teams/{teamId}`, `/organizations/{orgId}`, `/organizations/{orgId}/teams/{teamId}` |
| webhooks | `/v2/webhooks`, `/event-types/{id}`, `/oauth-clients/{id}`, `/organizations/{orgId}` |
| organizations (managed) | `/organizations/{orgId}/organizations` |

**Bookings is the one exception in that table.** The scoped mounts do not offer the full
booking surface — they support `list` only, plus `references` under a team scope and
`report`/`block` under an org scope. There is no scoped `cancel`, `confirm`, or `reschedule`.
Reusing `Resources::Bookings` wholesale would expose methods that 404. So bookings gets two
classes: `Resources::Bookings` (root, full surface) and `Resources::ScopedBookings`
(`list`, `references`, `report`, `block`) mounted under team and organization scopes. Every
other row in the table is one class genuinely reused.

Flat methods would force `create_organization_team_event_type_private_link` — a name that
encodes its own call graph. Worse, it would duplicate the *same* five CRUD bodies across
three prefixes.

### The pattern

**One collection class per sub-resource, constructed with an injected path scope.** The
collection class knows its own relative segment and its own methods. It does not know where
it is mounted. The `Scope` object supplies the prefix.

```ruby
# lib/caldotcom/scope.rb
Scope = Data.define(:prefix) do          # prefix e.g. "/v2/organizations/9/teams/3"
  def /(segment) = Scope.new("#{prefix}/#{segment}")
  def to_s = prefix
end
```

```ruby
module Caldotcom
  module Resources
    class EventTypes < Base
      def list(**params)      = paginate(:take_skip, scope, params)
      def get(id)             = unwrap(get_json(scope / id))
      def create(**body)      = unwrap(post_json(scope, body))
      def update(id, **body)  = unwrap(patch_json(scope / id, body))
      def delete(id)          = unwrap(delete_json(scope / id))

      def private_links(event_type_id) = PrivateLinks.new(connection, scope / event_type_id / "private-links")
      def webhooks(event_type_id)      = Webhooks.new(connection, scope / event_type_id / "webhooks")
    end
  end
end
```

`Resources::EventTypes` is instantiated three times with three different scopes and behaves
correctly in all three. That is the dependency-injection payoff: one reason to change (the
event-type endpoint contract), zero knowledge of its mount point.

### Resulting navigation

```ruby
client.event_types.list
client.teams(3).event_types.list
client.organizations(9).teams(3).event_types.list
client.organizations(9).teams(3).event_types.private_links(77).list

client.organizations(9).attributes.list
client.organizations(9).attributes.options(5).list
client.organizations(9).roles.permissions(2).replace(permissions: [...])
client.organizations(9).users(41).schedules.list  # UserScope — a mount point
client.organizations(9).organizations.list        # managed orgs — same Organizations class
client.organizations(9).teams(3).workflows.routing_form.list
```

`client.organizations(9).organizations` returns another `Resources::Organizations` with a
deeper scope. Managed organizations required zero new code.

### Rule for when a scope object exists

**Scope classes exist for exactly three resources: `TeamScope`, `OrganizationScope`, and
`UserScope`.**

Those three are the only *mount points* — the only ids under which many different shared
sub-resources hang (teams mount 12, organizations mount 12, users mount 4: `ooo`,
`schedules`, `conferencing`, `bookings`). A scope object earns its keep there because it
saves threading the same id through many factory calls.

**Everywhere else, the sub-resource factory takes the parent id as an argument** and lives on
the parent collection:

```ruby
client.event_types.private_links(77).list        # not event_types(77).private_links
client.organizations(9).attributes.options(5).list
client.organizations(9).roles.permissions(2).replace(permissions: [...])
client.oauth_clients.users("abc").list
```

Rationale: these ids have one or two children each. A scope class per id would add ~8
classes that each forward two methods — ceremony without a reason to change. The rule is
mechanical and has no borderline cases: *is this id a mount point for many unrelated
sub-resources? Team, organization, and user, yes. Everything else, no.*

Class count: ~28 resource classes plus 3 scope classes.

### Depth cap

Maximum navigable depth is 4 (`organizations(9).teams(3).event_types.private_links(77)`).
No chain in the API exceeds this.

---

## 3. Method naming

### Rules

| Operation shape | Method | Notes |
|---|---|---|
| `GET` collection | `list(**params)` | returns `Pagination::Page` when paginated, Array otherwise |
| `GET` member | `get(id)` | `get` alone on singleton resources (`client.me.get`) |
| `POST` collection | `create(**body)` |
| `PATCH` member | `update(id, **body)` |
| `PUT` member/collection | `replace(**body)` | reserved for true full replacement |
| `DELETE` member | `delete(id)` |
| `DELETE` collection (bulk) | `delete_all` | e.g. `DELETE /event-types/{id}/webhooks` |
| Custom action on a member | verb from the summary, id first | `cancel(uid, **body)` |
| Fixed singleton sub-path | noun method | `default` for `GET /schedules/default` |

Additional firm decisions:

- **`_all` suffix only for bulk-destructive vs single ambiguity.** `delete_all` vs `delete`.
  Never `list_all`.
- **Permissions triad.** `POST .../permissions` → `add(permissions:)`,
  `PUT .../permissions` → `replace(permissions:)`,
  `DELETE .../permissions` (body, many) → `remove(permissions:)`,
  `DELETE .../permissions/{permission}` → `remove_one(permission)`.
- **`me` sub-paths.** `GET /organizations/{orgId}/teams/me` → `client.organizations(9).teams.mine`.
  `mine`, not `me`, because `me` is a top-level resource and reusing it reads as the wrong noun.
- **Org-wide aggregate vs per-team.** `GET /organizations/{orgId}/teams/event-types` →
  `client.organizations(9).teams.event_types.list` (collection-level, no team id).
  Per-team is `client.organizations(9).teams(3).event_types.list`. Same class, different scope —
  the distinction is carried by the scope, not by a method name.
- **Boolean-ish checks.** `GET .../check` → `check` (returns the payload, not a boolean).
  No `?` suffix, because these return data, not predicates.
- **Redirect / OAuth-callback endpoints** (`/calendars/{calendar}/save`,
  `/calendars/{calendar}/connect`, `/conferencing/{app}/oauth/callback`, `/stripe/save`,
  `.../conferencing/{app}/oauth/auth-url`) are exposed as ordinary methods but are marked
  `raw: true` internally (§5) — they return `Response#body` without envelope unwrapping,
  because several return redirects or non-`{status,data}` bodies.
- Snake_case everywhere; hyphenated path segments become underscored method names
  (`routing-forms` → `routing_forms`, `verified-resources` → `verified_resources`).
- Path/id arguments are **positional**; everything else (query params and request bodies) is
  **keyword**. A method never mixes a body hash and a query hash — query params are keywords
  too, and the resource class knows which keywords belong in the query string from a
  `QUERY_PARAMS` constant.

### Method inventory (summarised per class)

Root resources:

| Class | Methods |
|---|---|
| `Me` | `get`, `update`, `booking_limits.get/update/clear`, `ooo` → `Ooo` |
| `Bookings` | `list`, `get(uid)`, `create`, `by_seat(seat_uid)`, `reschedule`, `request_reschedule`, `cancel`, `confirm`, `decline`, `mark_absent`, `reassign(uid, user_id = nil)`, `update_location`, `recordings`, `transcripts`, `calendar_links`, `references`, `conferencing_sessions`, `routing_trace`, `attendees(uid)` → `Attendees`, `add_guests`, `verification` → `Bookings::EmailVerification` (`send_code`, `check`, `verify_code`) |
| `EventTypes` | `list`, `get`, `create`, `update`, `delete`, `history(id)`, `scheduling_config(id)`, `crm_sync_errors(id)`, `webhooks(id)` → `Webhooks`, `private_links(id)` → `PrivateLinks` |
| `Schedules` | `list`, `get`, `create`, `update`, `delete`, `default` |
| `Slots` | `list`, `reservations` → `SlotReservations` (`create`, `get`, `update`, `delete`) |
| `Calendars` | `list`, `busy_times`, `connect(calendar)`, `save(calendar)`, `check(calendar)`, `credentials(calendar, **)`, `disconnect(calendar, **)`, `ics_feed` → `IcsFeed` (`save`, `check`), `event(calendar, uid)`, `update_event(calendar, uid, **)` |
| `SelectedCalendars` | `create`, `delete` |
| `DestinationCalendars` | `replace` |
| `Conferencing` | `list`, `connect(app)`, `disconnect(app)`, `auth_url(app)`, `oauth_callback(app, **)`, `make_default(app)`, `default` |
| `Webhooks` | `list`, `get`, `create`, `update`, `delete`, `delete_all` |
| `OauthClients` | `list`, `get`, `create`, `update`, `delete`, `users(client_id)` → `ManagedUsers`, `webhooks(client_id)` → `Webhooks` |
| `ManagedUsers` | `list`, `get`, `create`, `update`, `delete`, `force_refresh(user_id)` |
| `Oauth` | `refresh(client_id, **)` |
| `Auth` | `client(client_id)`, `token(**)` |
| `Insights` | `booking_kpi_stats`, `booking_event_trends`, `booking_average_duration`, `booking_members`, `routing_forms_by_status`, `routing_form_responses`, `routing_form_field_options`, `routing_form_response_headers`, `routing_failed_bookings_by_field`, `routing_routed_to_per_period` |
| `Stripe` | `connect`, `save`, `check` |
| `Credits` | `available`, `charge(**)` |
| `Notifications` | `subscribe_app_push(**)`, `unsubscribe_app_push(**)` |
| `VerifiedResources` | `emails` → `VerifiedEmails`, `phones` → `VerifiedPhones` |
| `VerifiedEmails` / `VerifiedPhones` | `list`, `get(id)`, `request_code(**)`, `verify(**)` |
| `RoutingForms` | `calculate_slots(routing_form_id, **)` |
| `ApiKeys` | `refresh(**)` |

Scoped families:

| Class | Methods |
|---|---|
| `Teams` (collection) | `list`, `create`, `get(id)`, `update(id, **)`, `delete(id)`, `mine` (org scope only), `event_types` (org scope only) |
| `TeamScope` | `get`, `update`, `delete`, `invite`, `bookings`, `event_types`, `memberships`, `roles`, `routing_forms`, `schedules`, `workflows`, `verified_resources`, `conferencing`, `stripe`, `users(user_id)` |
| `Organizations` (collection — managed-org mount only) | `list`, `create`, `get(id)`, `update(id, **)`, `delete(id)` |
| `OrganizationScope` | `attributes`, `bookings`, `delegation_credentials`, `memberships`, `roles`, `routing_forms`, `schedules`, `teams`, `users`, `webhooks`, `ooo`, `organizations` |
| `Users` (collection, org scope) | `list`, `create`, `update(id, **)`, `delete(id)` |
| `UserScope` | `bookings`, `conferencing` (`list`, `make_default`), `ooo`, `schedules` |
| `ScopedBookings` | `list`, `references(booking_uid)` (team scope), `report(**)` / `block(**)` (org scope) |
| `Attributes` | `list`, `get`, `create`, `update`, `delete`, `options(attr_id)` → `AttributeOptions`, `options_by_slug(slug)`, `assignments(user_id)`, `sync_history`, `sync_history_for(user_id)` |
| `AttributeOptions` | `list`, `create`, `update`, `delete`, `assigned`, `assign(user_id, **)`, `for_user(user_id)`, `unassign(user_id, option_id)`, `update_assignment(user_id, option_id, **)` |
| `Memberships` | `list`, `get`, `create`, `update`, `delete` |
| `Roles` | `list`, `get`, `create`, `update`, `delete`, `permissions(role_id)` → `Permissions` |
| `Permissions` | `list`, `add`, `replace`, `remove`, `remove_one` |
| `RoutingFormsScoped` | `list`, `responses(form_id)` → `RoutingFormResponses` |
| `RoutingFormResponses` | `list`, `create`, `update` |
| `Workflows` | `list`, `get`, `create`, `update`, `delete`, `routing_form` → `RoutingFormWorkflows` |
| `Ooo` | `list`, `create`, `update`, `delete` |
| `DelegationCredentials` | `list`, `get`, `create`, `update`, `delete`, `reset_rotation(id)` |
| `PrivateLinks` | `list`, `create`, `update`, `delete` |
| `Attendees` | `list`, `get`, `create` |

Every one of the 209 operations lands in exactly one of these methods. The organization's
143 operations are covered by ~14 classes because 9 of those classes are shared with the
team and root mounts.

---

## 4. Types

### Strategy

**Type the main resource outputs. Pass and receive plain hashes for deep nested bodies.**

593 schemas exist. Typing all of them would produce a gem that is 90% ceremony and that
breaks on every additive change Cal.com ships. Concretely:

- **Output types (`Data.define`): ~30 classes.** One per primary resource returned at the
  top of a `data` payload — `Booking`, `Attendee`, `Team`, `Membership`, `EventType`,
  `Schedule`, `Slot`, `SlotReservation`, `User`, `ManagedUser`, `OrganizationRole`,
  `Permission`, `Webhook`, `Attribute`, `AttributeOption`, `RoutingForm`,
  `RoutingFormResponse`, `Workflow`, `OooEntry`, `PrivateLink`, `Calendar`, `BusyTime`,
  `ConferencingApp`, `DelegationCredential`, `VerifiedEmail`, `VerifiedPhone`, `OauthClient`,
  `Tokens`, `Organization`, `Credits`.
- **Nested sub-objects that are read frequently get types too** (`Attendee`, `BookingHost`,
  `ScheduleAvailability`, `Location`), constructed lazily by the parent's `from_h`.
- **Everything else is a Hash with symbol keys.** Insights payloads, event-type booking
  fields, workflow steps, metadata, CRM sync payloads — all hashes.
- **All request bodies are hashes.** No input types. A `Data.define` on the input side buys
  nothing but a translation layer that goes stale; validation belongs to the server.

Every output type carries a `#raw` attribute holding the untouched hash, so no field is ever
unreachable because the gem is a version behind:

```ruby
Booking = Data.define(:uid, :status, :start, :end, :event_type_id, :attendees,
                      :api_version, :raw) do
  def self.from_h(hash, api_version:)
    new(uid: hash[:uid], status: hash[:status], start: hash[:start], end: hash[:end],
        event_type_id: hash[:eventTypeId],
        attendees: Array(hash[:attendees]).map { Attendee.from_h(_1) },
        api_version:, raw: hash)
  end

  def recurring? = raw.key?(:recurringEventId)
  def seated?    = raw.key?(:seatUid) || raw.key?(:seatsPerTimeSlot)
end
```

Booking (above) and Schedule need hand-written `from_h` logic. Every other type is a simple
struct and is declared in one line via `Types::Support.define`, which appends `:raw` and
mixes in the standard `.from_h` (ADR-0001):

```ruby
Attendee = Support.define(:name, :email, :timezone, :phone_number, :language)
```

### Polymorphic bookings

`GetBookingsOutput_2026_05_01` is `oneOf` over `BookingOutput_2024_08_13`,
`RecurringBookingOutput_2024_08_13`, `GetSeatedBookingOutput_2024_08_13`,
`GetRecurringSeatedBookingOutput_2024_08_13`, and more. There is **no discriminator field**
in the spec.

Decision: **one loose `Booking` type, no subclasses, no union dispatch.** The four variants
share the same core fields and differ only by the presence of extras. Modelling them as four
Ruby classes forces callers to case on type for no benefit, and any new variant Cal.com adds
would raise instead of degrade.

Instead:
- `Booking` types the fields common to all variants.
- Variant-specific fields are reached via `#raw[:recurringEventId]`, `#raw[:seatUid]`, etc.
- Predicates (`#recurring?`, `#seated?`) answer the shape question without exposing a class
  hierarchy.
- `#api_version` records which `cal-api-version` produced the payload, because the same
  endpoint returns different shapes under `2024-08-13`, `2026-02-25`, and `2026-05-01`. A
  caller inspecting `#raw` must know which contract it is reading; storing the version on
  the object is the only honest way to tell them.

The same "loose type + raw + predicates" rule applies anywhere else the spec uses `oneOf`
without a discriminator.

### Key naming

The API is camelCase throughout. Response hashes are deep-symbolised but **not**
snake_cased — `raw` mirrors the wire exactly. Typed attributes are snake_case; the mapping
lives in each type's `from_h`. Request bodies are passed through as given, with top-level
snake_case keys camelised by the request builder so callers can write
`create(event_type_id: 5)`.

---

## 5. Envelope, errors, pagination

### Envelope

Contrary to `docs/spec-analysis.md`, **responses are wrapped**. Every sampled output schema
declares `required: ["status", "data"]` with `status` an enum of `success` / `error`:

```json
{ "status": "success", "data": { ... } }
```

`Response` unwraps to `data` and hands it to the resource, which types it or returns the
hash. Rules:

1. If the body parses to a Hash with a `status` key, return `body[:data]`.
2. If `status == "error"`, raise from `body[:error]` even on HTTP 200 — Cal.com sometimes
   reports application errors inside a 2xx envelope.
3. If the body has no envelope, is empty, or is not JSON, return it as-is. Roughly six
   operations have no response schema at all (`GET /slots`,
   `GET /credits/available`, `DELETE .../roles/{roleId}/permissions`,
   `GET /bookings/verification/email/check`, and the OAuth callbacks). Unwrapping must not
   assume `data` exists.
4. `204` and empty-body responses return `nil`.
5. Methods marked `raw: true` (redirect/callback endpoints, §3) skip steps 1–2 entirely.

### Errors

```
Caldotcom::Error                       # StandardError; everything the gem raises
├── ConfigurationError                 # missing/blank api_key, bad base_url
├── ConnectionError                    # socket, DNS, TLS
│   └── TimeoutError
├── ApiError                           # a response was received; carries status, body, request_id
│   ├── ClientError                    # 4xx
│   │   ├── AuthenticationError        # 401
│   │   ├── PermissionError            # 403
│   │   ├── NotFoundError              # 404
│   │   ├── ConflictError              # 409
│   │   ├── UnprocessableEntityError   # 422
│   │   └── RateLimitError             # 429  — exposes #retry_after
│   └── ServerError                    # 5xx
└── ResponseError                      # envelope said status:"error" on a 2xx
```

`ApiError` exposes `#status`, `#code`, `#message`, `#body`, `#request_id`. Mapping from HTTP
status to class is a frozen hash in `errors.rb`; unmapped 4xx/5xx fall back to
`ClientError`/`ServerError`. No `method_missing`, no dynamic class creation.

### Pagination — three shapes, not one

`spec-analysis.md` claims a single take/skip scheme. The spec has three, and a take/skip
enumerator would loop forever or return page one repeatedly on the others:

| Shape | Count | Endpoints |
|---|---|---|
| `take` / `skip` | 41 | most list endpoints (organizations attributes/memberships/roles/teams/schedules/routing-forms, teams memberships/schedules, webhooks, verified-resources, event-type webhooks, …) |
| `limit` / `cursor` | 7 | `GET /bookings`, `GET /organizations/{orgId}/bookings`, `GET /event-types/{id}/history`, `GET /event-types/{id}/crm-sync-errors`, `GET /organizations/{orgId}/attributes/sync-history`, `.../sync-history/user/{userId}`, `.../attributes/assignments/{userId}/history` |
| `limit` / `offset` | 1 | `GET /oauth-clients/{clientId}/users` |

`take` bounds are not uniform either: 31 endpoints are `min 1, max 250, default 250`, three
are `max 250, default 100`, one is `max 1000`, six declare no bounds at all. The gem does
**not** hard-code 250; it uses the caller's `take` if given and otherwise omits the param,
letting the server apply its own default. `PAGE_SIZE_CAP = 250` exists only as a guard that
clamps caller-supplied values on the take/skip strategy.

Design: **one strategy object per shape behind a single `Enumerable` facade.**

```ruby
module Caldotcom
  module Pagination
    # All three share one signature so Page never branches on strategy type.
    #   first_params(user_params)                     -> Hash
    #   next_params(prev_params, page_items, envelope) -> Hash or nil (nil = done)

    class TakeSkip     # nil when page_items.size < effective take
    class LimitOffset  # nil when page_items.size < effective limit
    class LimitCursor  # nil when envelope.dig(:pagination, :hasMore) is false
                       #        or  envelope.dig(:pagination, :nextCursor) is nil

    class Page
      include Enumerable
      # yields typed items across pages; #each_page yields arrays; #to_a materialises
    end
  end
end
```

Each `list` method names its strategy:

```ruby
def list(**params) = paginate(:limit_cursor, scope, params, type: Types::Booking)
```

Caller API:

```ruby
client.bookings.list(status: "upcoming")           # => Pagination::Page (lazy)
client.bookings.list(status: "upcoming").first(10) # two HTTP calls at most
client.bookings.list.each_page { |page| ... }      # page-at-a-time
client.bookings.list.to_a                          # materialise everything
```

`Page` is lazy — constructing it performs no HTTP. `#each` fetches page 1 on first
iteration. A `MAX_PAGES` safety valve (default 1000) raises `Error` rather than spinning
forever if the server misbehaves.

**Cursor location (verified).** Cursor-paginated envelopes carry a **third top-level key**
alongside `status` and `data`:

```json
{ "status": "success",
  "data": [ ... ],
  "pagination": { "nextCursor": "eyJ2IjoxLCJ...", "hasMore": true } }
```

`CursorPaginationMeta_2026_05_01` requires both `nextCursor` (nullable string) and `hasMore`
(boolean); the spec states `nextCursor` is `null` when `hasMore` is `false`. `LimitCursor`
reads `hasMore` first and `nextCursor` second — `hasMore` is the authoritative signal.

This is why `Page` is handed the **whole envelope**, not just the unwrapped `data`: the
paging metadata lives outside `data`. `Response` therefore exposes both `#data` and
`#envelope`; the ordinary non-paginated path uses `#data` only.

**No dual-pagination endpoints.** `GET /v2/bookings` accepts `limit`/`cursor` and does *not*
accept `take`/`skip` — checked against its full parameter list. The three shapes partition
cleanly; no endpoint needs a preference rule.

---

## 6. Configuration

```ruby
Caldotcom.configure do |c|
  c.api_key       = ENV["CAL_API_KEY"]     # required, "cal_"-prefixed
  c.base_url      = "https://api.cal.com"  # default
  c.client_id     = ENV["CAL_CLIENT_ID"]   # optional, OAuth-client auth
  c.client_secret = ENV["CAL_SECRET_KEY"]  # optional, sent as x-cal-secret-key
  c.api_version   = nil                    # optional global PIN — see below
  c.timeout       = 30
  c.open_timeout  = 10
  c.max_retries   = 2                      # 429 + 5xx only, exponential backoff
  c.user_agent    = "caldotcom-api/#{Caldotcom::VERSION}"
end

client = Caldotcom::Client.new                          # uses global config
client = Caldotcom::Client.new(api_key: "cal_...")      # per-instance override
```

`Configuration` is a `Data.define` built by the block-style builder; the client holds a
frozen instance. `Client.new` with no api_key and no global config raises
`ConfigurationError` immediately, not on first request.

### cal-api-version is NOT one global default

This is the most important configuration decision, and it contradicts the brief. The header
takes **six different values keyed by resource family**, and bookings alone spans three:

| Version | Applies to |
|---|---|
| `2026-05-01` | `GET /v2/bookings` |
| `2026-02-25` | most other bookings operations (16 ops) |
| `2024-08-13` | legacy bookings operations (6 ops) |
| `2024-09-04` | slots, some event-types, some organizations (13 ops) |
| `2024-06-14` | event-types create/update (8 ops) |
| `2024-06-11` | schedules (6 ops) |

Therefore:

- Each operation declares its version as a constant beside the method, collected in
  `Caldotcom::ApiVersion` as a frozen hash keyed by operation identifier. The connection
  sends the header only for operations that declare one.
- `config.api_version` is a **global override for pinning**, defaulting to `nil` (meaning:
  use the per-operation value). Setting it forces one version everywhere, which is
  occasionally what an integrator debugging a migration wants and otherwise a footgun. It is
  documented as such.
- A per-call escape hatch exists: `client.bookings.list(api_version: "2024-08-13")`. The
  returned `Booking#api_version` reflects whatever was actually sent.

### OAuth-client credentials are genuinely optional

Probed: of the 118 operations accepting `x-cal-secret-key`, **105 declare it
`required: false`** and 13 declare it required (the `/v2/oauth-clients/{clientId}/*` managed
user and webhook endpoints, plus `/v2/oauth/{clientId}/refresh`). So:

- `client_secret` / `client_id` are optional config.
- The connection attaches `x-cal-secret-key` / `x-cal-client-id` whenever they are
  configured and the operation accepts them; `Authorization: Bearer` is always sent when an
  api_key is present.
- The 13 required-secret operations live on `Resources::OauthClients` and
  `Resources::Oauth`. Those classes raise `ConfigurationError` at construction if
  `client_secret` is missing, so the failure surfaces at `client.oauth_clients` rather than
  as a 401 three calls later.

### Object collaboration

```
Client ── Configuration (frozen Data)
   │
   └── Connection ── Net::HTTP  (retries, headers, timeouts; no domain knowledge)
          ▲
          │ injected
   Resources::Base ── Scope (path prefix)
          │
          ├── Response  (envelope unwrap, error dispatch)
          └── Pagination::Page ── strategy (TakeSkip | LimitCursor | LimitOffset)
```

`Connection` knows HTTP and nothing about Cal.com resources. `Resources::*` know paths and
nothing about sockets. `Types::*` know field mapping and nothing about either. Each class has
one reason to change.

---

## Corrections to prior analysis

`docs/spec-analysis.md` is wrong on three points; they were re-verified against
`docs/openapi.json` and should not be re-derived:

1. **Lines 22 and 463 — "responses return the resource directly, not wrapped."** False.
   Every sampled output schema requires `{status, data}`. See §5.
2. **Lines 18–20 and 464 — "pagination is take/skip, default 250, max 250."** Incomplete on
   both counts. Three pagination shapes exist, and `take` bounds vary across four different
   schemas. See §5.
3. **Line 465 — "cal-api-version required on 50 endpoints."** The header appears on 50
   operations but carries six distinct values; there is no single default. See §6.
4. **The "ORGANIZATIONS" heading implies a root organizations resource.** There is none —
   no `GET`/`POST /v2/organizations` exists. All 143 operations are `orgId`-scoped. See §1.

Additionally, the api-wrapper skill references named in the brief
(`ruby-design/client-pattern.md`, `ruby-design/pagination.md`, `ruby-design/oo-principles.md`,
`discovery/auth-patterns.md`) **do not exist** — only stub `reference.md` files are present
under `/home/jared/dev/cc-plugins/api-wrapper/skills/api-wrapper/references/`. This design
follows Sandi Metz principles directly rather than a skill-supplied pattern catalogue.
