---
id: "0001"
date: 2026-08-02
status: Accepted
supersedes:
superseded-by:
affected-paths: [lib/caldotcom/types/, lib/caldotcom/types/support.rb, test/caldotcom/types/support_test.rb]
affected-components: [Types, Types::Support]
---

# 0001 — Declare simple API types via Support.define, not hand-written Data.define boilerplate

## Context

The gem models ~30 Cal.com API payloads as Ruby Data classes under lib/caldotcom/types/. Each simple type repeated an identical three-line `def self.from_h; Support.build(self, hash); end` block, restating the same knowledge (types are built via Support.build) in every file. flay flagged this as the codebase's largest duplication cluster (~530 mass across five findings). The members lists themselves are genuine per-type data, not duplication. The repo is Zeitwerk-loaded, so the file-to-constant mapping must be preserved.

## Decision

Support gains `Support.define(*members)`, which builds `Data.define(*members, :raw)` and extends it with a small `Support::FromH` role module providing `.from_h(hash, **extra)` delegating to `Support.build`. Every simple type file collapses to a single declarative line, e.g. `Attendee = Support.define(:name, :email, :timezone, :phone_number, :language)`. One file per type is retained. Types with custom construction or behavior (Booking, Schedule) keep hand-written Data.define blocks and are the sanctioned escape hatch.

## Consequences

Easier: changing how types are constructed happens in one place; new simple types are one-liners; flay total dropped from 1267 to 737 with all types findings eliminated. Harder: readers must know Support.define appends :raw and mixes in .from_h (documented on the method); the definition site of .from_h is one indirection away from each type file.

## Alternatives rejected

1) Keep the duplicated boilerplate: rejected because the from_h blocks were identical knowledge-duplication, requiring shotgun edits across ~30 files for any construction change. 2) Single manifest file defining all types in a loop (types-as-pure-data): rejected because loop-defined constants break Zeitwerk's file-to-constant mapping (requiring ignore/eager-load carve-outs) and destroy grep-to-definition for every type name. 3) A common superclass: rejected because 'constructible from a wire hash' is a role shared across otherwise-unrelated value types, not an is-a specialization; a module extension is the narrower mechanism (POODR ch. 7).
