# frozen_string_literal: true

module Caldotcom
  # cal-api-version values, grouped by the six version buckets identified in
  # docs/design.md §6. Resource methods reference these constants next to
  # the request they make; Connection sends the header only when a version
  # is given (nil means "operation doesn't declare one").
  module ApiVersion
    BOOKINGS_LIST = "2026-05-01"    # GET /v2/bookings
    BOOKINGS_V2 = "2026-02-25"      # most other bookings operations
    BOOKINGS_LEGACY = "2024-08-13"  # legacy bookings operations
    SLOTS = "2024-09-04"            # slots, some event-types, some organizations
    EVENT_TYPES_WRITE = "2024-06-14" # event-types create/update
    SCHEDULES = "2024-06-11"        # schedules
  end
end
