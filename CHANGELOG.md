# Changelog

All notable changes to this project will be documented in this file.

## [0.1.0] - Unreleased

- Initial release: full Cal.com API v2 coverage (209 operations) across
  ~28 resource classes and 3 scope classes (`TeamScope`, `OrganizationScope`,
  `UserScope`), ~30 typed `Data.define` outputs, three pagination strategies
  behind a lazy `Enumerable` facade, envelope unwrapping, per-operation
  `cal-api-version` headers, and optional OAuth-client credentials.
