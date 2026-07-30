# Cal.com API v2 - OpenAPI Spec Analysis

## Base URL & Authentication

**Base URL:** https://api.cal.com (relative paths in spec)

**Default Auth Header:**
```
Authorization: Bearer <api_key>
```
Where `<api_key>` must be prefixed with `cal_` (e.g., `cal_xxxxxxxxxxxx`)

**Special Header (50 endpoints):**
- `cal-api-version`: Required on organization/team/event-type endpoints

## Pagination Pattern

List endpoints use cursor-based query parameters:
- **take**: Limit (default 250, max 250)
- **skip**: Offset (default 0)

Response envelope shape: Direct response objects (no wrapper)

## Resources Overview (22 Total, 209 Endpoints)

### ORGANIZATIONS (143 operations)

| Method | Path | Summary | Key Params | Request | Response |
|--------|------|---------|------------|---------|----------|
| GET | `/v2/organizations/{orgId}/attributes` | Get all attributes | orgId, take, skip | - | GetOrganizationAttributesOutput |
| POST | `/v2/organizations/{orgId}/attributes` | Create an attribute | orgId | CreateOrganizationAttributeInput | CreateOrganizationAttributesOutput |
| GET | `/v2/organizations/{orgId}/attributes/{attributeId}` | Get an attribute | orgId, attributeId | - | GetSingleAttributeOutput |
| PATCH | `/v2/organizations/{orgId}/attributes/{attributeId}` | Update an attribute | orgId, attributeId | UpdateOrganizationAttributeInput | UpdateOrganizationAttributesOutput |
| DELETE | `/v2/organizations/{orgId}/attributes/{attributeId}` | Delete an attribute | orgId, attributeId | - | DeleteOrganizationAttributesOutput |
| POST | `/v2/organizations/{orgId}/attributes/{attributeId}/options` | Create an attribute option | orgId, attributeId | CreateOrganizationAttributeOptionInput | CreateAttributeOptionOutput |
| GET | `/v2/organizations/{orgId}/attributes/{attributeId}/options` | Get all attribute options | orgId, attributeId | - | GetAllAttributeOptionOutput |
| DELETE | `/v2/organizations/{orgId}/attributes/{attributeId}/options/{optionId}` | Delete an attribute option | orgId, attributeId, optionId | - | DeleteAttributeOptionOutput |
| PATCH | `/v2/organizations/{orgId}/attributes/{attributeId}/options/{optionId}` | Update an attribute option | orgId, attributeId, optionId | UpdateOrganizationAttributeOptionInput | UpdateAttributeOptionOutput |
| GET | `/v2/organizations/{orgId}/attributes/{attributeId}/options/assigned` | Get all assigned attribute options by attribute ID | orgId, attributeId, skip, take, assignedO | - | GetAllAttributeAssignedOptionOutput |
| GET | `/v2/organizations/{orgId}/attributes/slugs/{attributeSlug}/options/assigned` | Get all assigned attribute options by attribute slu | orgId, attributeSlug, skip, take, assigne | - | GetAllAttributeAssignedOptionOutput |
| POST | `/v2/organizations/{orgId}/attributes/options/{userId}` | Assign an attribute to a user | orgId, userId | AssignOrganizationAttributeOptionToUserInput | AssignOptionUserOutput |
| GET | `/v2/organizations/{orgId}/attributes/options/{userId}` | Get all attribute options for a user | orgId, userId | - | GetOptionUserOutput |
| PATCH | `/v2/organizations/{orgId}/attributes/options/{userId}/{attributeOptionId}` | Update an attribute assignment for a user | orgId, userId, attributeOptionId | UpdateOrganizationAttributeOptionUserInput | UpdateOptionUserOutput |
| DELETE | `/v2/organizations/{orgId}/attributes/options/{userId}/{attributeOptionId}` | Unassign an attribute from a user | orgId, userId, attributeOptionId | - | UnassignOptionUserOutput |
| GET | `/v2/organizations/{orgId}/attributes/assignments/{userId}/history` | Get attribute assignment history for a user | orgId, userId, limit, cursor | - | GetAttributeAssignmentHistoryOutput |
| GET | `/v2/organizations/{orgId}/attributes/sync-history` | Get attribute sync history | orgId, limit, cursor | - | GetAttributeSyncHistoryOutput |
| GET | `/v2/organizations/{orgId}/attributes/sync-history/user/{userId}` | Get sync history for a specific user | orgId, userId, limit, cursor | - | GetAttributeSyncHistoryOutput |
| GET | `/v2/organizations/{orgId}/bookings` | Get organization bookings (cursor pagination) | x-cal-secret-key, x-cal-client-id, status | - | GetBookingsOutput_2026_05_01 |
| POST | `/v2/organizations/{orgId}/bookings/report` | Report an organization booking | x-cal-secret-key, x-cal-client-id, orgId | ReportOrgBookingInput | ReportOrgBookingOutput |
| POST | `/v2/organizations/{orgId}/bookings/block` | Block an organization booking attendee | x-cal-secret-key, x-cal-client-id, orgId | BlockOrgBookingInput | BlockOrgBookingOutput |
| GET | `/v2/organizations/{orgId}/delegation-credentials` | Get all delegation credentials of your organization | x-cal-secret-key, x-cal-client-id, orgId, | - | GetDelegationCredentialsOutput |
| POST | `/v2/organizations/{orgId}/delegation-credentials` | Save delegation credentials for your organization | x-cal-secret-key, x-cal-client-id, orgId | - | CreateDelegationCredentialOutput |
| GET | `/v2/organizations/{orgId}/delegation-credentials/{credentialId}` | Get a delegation credential of your organization | x-cal-secret-key, x-cal-client-id, orgId, | - | GetDelegationCredentialOutput |
| PATCH | `/v2/organizations/{orgId}/delegation-credentials/{credentialId}` | Update delegation credentials of your organization | x-cal-secret-key, x-cal-client-id, orgId, | UpdateDelegationCredentialInput | UpdateDelegationCredentialOutput |
| DELETE | `/v2/organizations/{orgId}/delegation-credentials/{credentialId}` | Delete delegation credentials of your organization | x-cal-secret-key, x-cal-client-id, orgId, | - | DeleteDelegationCredentialOutput |
| POST | `/v2/organizations/{orgId}/delegation-credentials/{credentialId}/reset-rotation` | Reset a blocked delegation credential's secret rota | x-cal-secret-key, x-cal-client-id, orgId, | - | ResetDelegationCredentialRotationOutput |
| GET | `/v2/organizations/{orgId}/memberships` | Get all memberships | x-cal-secret-key, x-cal-client-id, orgId, | - | GetAllOrgMemberships |
| POST | `/v2/organizations/{orgId}/memberships` | Create a membership | x-cal-secret-key, x-cal-client-id, orgId | - | CreateOrgMembershipOutput |
| GET | `/v2/organizations/{orgId}/memberships/{membershipId}` | Get a membership | x-cal-secret-key, x-cal-client-id, orgId, | - | GetOrgMembership |
| DELETE | `/v2/organizations/{orgId}/memberships/{membershipId}` | Delete a membership | x-cal-secret-key, x-cal-client-id, orgId, | - | DeleteOrgMembership |
| PATCH | `/v2/organizations/{orgId}/memberships/{membershipId}` | Update a membership | x-cal-secret-key, x-cal-client-id, orgId, | UpdateOrgMembershipDto | UpdateOrgMembership |
| POST | `/v2/organizations/{orgId}/roles` | Create a new organization role | x-cal-secret-key, x-cal-client-id, orgId | CreateOrgRoleInput | CreateOrgRoleOutput |
| GET | `/v2/organizations/{orgId}/roles` | Get all organization roles | x-cal-secret-key, x-cal-client-id, orgId, | - | GetAllOrgRolesOutput |
| GET | `/v2/organizations/{orgId}/roles/{roleId}` | Get a specific organization role | x-cal-secret-key, x-cal-client-id, orgId, | - | GetOrgRoleOutput |
| PATCH | `/v2/organizations/{orgId}/roles/{roleId}` | Update an organization role | x-cal-secret-key, x-cal-client-id, orgId, | UpdateOrgRoleInput | UpdateOrgRoleOutput |
| DELETE | `/v2/organizations/{orgId}/roles/{roleId}` | Delete an organization role | x-cal-secret-key, x-cal-client-id, orgId, | - | DeleteOrgRoleOutput |
| POST | `/v2/organizations/{orgId}/roles/{roleId}/permissions` | Add permissions to an organization role (single or  | x-cal-secret-key, x-cal-client-id, orgId, | CreateOrgRolePermissionsInput | GetOrgRolePermissionsOutput |
| GET | `/v2/organizations/{orgId}/roles/{roleId}/permissions` | List permissions for an organization role | x-cal-secret-key, x-cal-client-id, orgId, | - | GetOrgRolePermissionsOutput |
| PUT | `/v2/organizations/{orgId}/roles/{roleId}/permissions` | Replace all permissions for an organization role | x-cal-secret-key, x-cal-client-id, orgId, | CreateOrgRolePermissionsInput | GetOrgRolePermissionsOutput |
| DELETE | `/v2/organizations/{orgId}/roles/{roleId}/permissions` | Remove multiple permissions from an organization ro | x-cal-secret-key, x-cal-client-id, orgId, | - | - |
| DELETE | `/v2/organizations/{orgId}/roles/{roleId}/permissions/{permission}` | Remove a permission from an organization role | x-cal-secret-key, x-cal-client-id, orgId, | - | - |
| GET | `/v2/organizations/{orgId}/routing-forms` | Get organization routing forms | orgId, skip, take, sortCreatedAt, sortUpd | - | GetRoutingFormsOutput |
| GET | `/v2/organizations/{orgId}/routing-forms/{routingFormId}/responses` | Get routing form responses | orgId, routingFormId, skip, take, sortCre | - | GetRoutingFormResponsesOutput |
| POST | `/v2/organizations/{orgId}/routing-forms/{routingFormId}/responses` | Create routing form response and get available slot | orgId, routingFormId, start, end, timeZon | - | CreateRoutingFormResponseOutput |
| PATCH | `/v2/organizations/{orgId}/routing-forms/{routingFormId}/responses/{responseId}` | Update routing form response | orgId, routingFormId, responseId | UpdateRoutingFormResponseInput | UpdateRoutingFormResponseOutput |
| GET | `/v2/organizations/{orgId}/schedules` | Get all schedules | x-cal-secret-key, x-cal-client-id, orgId, | - | GetSchedulesOutput_2024_06_11 |
| GET | `/v2/organizations/{orgId}/teams` | Get all teams | x-cal-secret-key, x-cal-client-id, orgId, | - | OrgTeamsOutputResponseDto |
| POST | `/v2/organizations/{orgId}/teams` | Create a team | x-cal-secret-key, x-cal-client-id, orgId | CreateOrgTeamDto | OrgTeamOutputResponseDto |
| GET | `/v2/organizations/{orgId}/teams/me` | Get teams membership for user | x-cal-secret-key, x-cal-client-id, orgId, | - | OrgMeTeamsOutputResponseDto |
| GET | `/v2/organizations/{orgId}/teams/{teamId}` | Get a team | x-cal-secret-key, x-cal-client-id, teamId | - | OrgTeamOutputResponseDto |
| DELETE | `/v2/organizations/{orgId}/teams/{teamId}` | Delete a team | x-cal-secret-key, x-cal-client-id, orgId, | - | OrgTeamOutputResponseDto |
| PATCH | `/v2/organizations/{orgId}/teams/{teamId}` | Update a team | x-cal-secret-key, x-cal-client-id, orgId, | UpdateOrgTeamDto | OrgTeamOutputResponseDto |
| GET | `/v2/organizations/{orgId}/teams/{teamId}/bookings` | Get organization team bookings | x-cal-secret-key, x-cal-client-id, status | - | GetBookingsOutput_2024_08_13 |
| GET | `/v2/organizations/{orgId}/teams/{teamId}/bookings/{bookingUid}/references` | Get booking references | x-cal-secret-key, x-cal-client-id, bookin | - | BookingReferencesOutput_2024_08_13 |
| POST | `/v2/organizations/{orgId}/teams/{teamId}/conferencing/{app}/connect` | Connect your conferencing application to a team | teamId, orgId, app | - | ConferencingAppOutputResponseDto |
| GET | `/v2/organizations/{orgId}/teams/{teamId}/conferencing/{app}/oauth/auth-url` | Get OAuth conferencing app's auth URL for a team | teamId, orgId, app, returnTo, onErrorRetu | - | GetConferencingAppsOauthUrlResponseDto |
| GET | `/v2/organizations/{orgId}/teams/{teamId}/conferencing` | List team conferencing applications | teamId, orgId | - | ConferencingAppsOutputResponseDto |
| POST | `/v2/organizations/{orgId}/teams/{teamId}/conferencing/{app}/default` | Set team default conferencing application | teamId, app, orgId | - | SetDefaultConferencingAppOutputResponseDto |
| GET | `/v2/organizations/{orgId}/teams/{teamId}/conferencing/default` | Get team default conferencing application | teamId, orgId | - | GetDefaultConferencingAppOutputResponseDto |
| DELETE | `/v2/organizations/{orgId}/teams/{teamId}/conferencing/{app}/disconnect` | Disconnect team conferencing application | teamId, app, orgId | - | DisconnectConferencingAppOutputResponseDto |
| GET | `/v2/organizations/{orgId}/teams/{teamId}/conferencing/{app}/oauth/callback` | Save conferencing app OAuth credentials | state, code, teamId, orgId, app | - | - |
| POST | `/v2/organizations/{orgId}/teams/{teamId}/event-types` | Create an event type | x-cal-secret-key, x-cal-client-id, teamId | CreateTeamEventTypeInput_2024_06_14 | CreateTeamEventTypeOutput |
| GET | `/v2/organizations/{orgId}/teams/{teamId}/event-types` | Get team event types | x-cal-secret-key, x-cal-client-id, teamId | - | GetTeamEventTypesOutput |
| GET | `/v2/organizations/{orgId}/teams/{teamId}/event-types/{eventTypeId}` | Get an event type | x-cal-secret-key, x-cal-client-id, teamId | - | GetTeamEventTypeOutput |
| PATCH | `/v2/organizations/{orgId}/teams/{teamId}/event-types/{eventTypeId}` | Update a team event type | x-cal-secret-key, x-cal-client-id, teamId | UpdateTeamEventTypeInput_2024_06_14 | UpdateTeamEventTypeOutput |
| DELETE | `/v2/organizations/{orgId}/teams/{teamId}/event-types/{eventTypeId}` | Delete a team event type | x-cal-secret-key, x-cal-client-id, teamId | - | DeleteTeamEventTypeOutput |
| POST | `/v2/organizations/{orgId}/teams/{teamId}/event-types/{eventTypeId}/create-phone-call` | Create a phone call | x-cal-secret-key, x-cal-client-id, teamId | CreatePhoneCallInput | CreatePhoneCallOutput |
| GET | `/v2/organizations/{orgId}/teams/event-types` | Get all team event types | x-cal-secret-key, x-cal-client-id, orgId, | - | GetTeamEventTypesOutput |
| POST | `/v2/organizations/{orgId}/teams/{teamId}/event-types/{eventTypeId}/private-links` | Create a private link for a team event type | x-cal-secret-key, x-cal-client-id, teamId | CreatePrivateLinkInput | CreatePrivateLinkOutput |
| GET | `/v2/organizations/{orgId}/teams/{teamId}/event-types/{eventTypeId}/private-links` | Get all private links for a team event type | x-cal-secret-key, x-cal-client-id, teamId | - | GetPrivateLinksOutput |
| PATCH | `/v2/organizations/{orgId}/teams/{teamId}/event-types/{eventTypeId}/private-links/{linkId}` | Update a private link for a team event type | x-cal-secret-key, x-cal-client-id, teamId | - | UpdatePrivateLinkOutput |
| DELETE | `/v2/organizations/{orgId}/teams/{teamId}/event-types/{eventTypeId}/private-links/{linkId}` | Delete a private link for a team event type | x-cal-secret-key, x-cal-client-id, teamId | - | DeletePrivateLinkOutput |
| POST | `/v2/organizations/{orgId}/teams/{teamId}/invite` | Create team invite link | x-cal-secret-key, x-cal-client-id, orgId, | - | CreateInviteOutputDto |
| GET | `/v2/organizations/{orgId}/teams/{teamId}/memberships` | Get all memberships | x-cal-secret-key, x-cal-client-id, orgId, | - | OrgTeamMembershipsOutputResponseDto |
| POST | `/v2/organizations/{orgId}/teams/{teamId}/memberships` | Create a membership | x-cal-secret-key, x-cal-client-id, orgId, | CreateOrgTeamMembershipDto | OrgTeamMembershipOutputResponseDto |
| GET | `/v2/organizations/{orgId}/teams/{teamId}/memberships/{membershipId}` | Get a membership | x-cal-secret-key, x-cal-client-id, orgId, | - | OrgTeamMembershipOutputResponseDto |
| DELETE | `/v2/organizations/{orgId}/teams/{teamId}/memberships/{membershipId}` | Delete a membership | x-cal-secret-key, x-cal-client-id, orgId, | - | OrgTeamMembershipOutputResponseDto |
| PATCH | `/v2/organizations/{orgId}/teams/{teamId}/memberships/{membershipId}` | Update a membership | x-cal-secret-key, x-cal-client-id, orgId, | UpdateOrgTeamMembershipDto | OrgTeamMembershipOutputResponseDto |
| POST | `/v2/organizations/{orgId}/teams/{teamId}/roles` | Create a new organization team role | x-cal-secret-key, x-cal-client-id, orgId, | CreateTeamRoleInput | CreateTeamRoleOutput |
| GET | `/v2/organizations/{orgId}/teams/{teamId}/roles` | Get all organization team roles | x-cal-secret-key, x-cal-client-id, orgId, | - | GetAllTeamRolesOutput |
| GET | `/v2/organizations/{orgId}/teams/{teamId}/roles/{roleId}` | Get a specific organization team role | x-cal-secret-key, x-cal-client-id, orgId, | - | GetTeamRoleOutput |
| PATCH | `/v2/organizations/{orgId}/teams/{teamId}/roles/{roleId}` | Update an organization team role | x-cal-secret-key, x-cal-client-id, orgId, | UpdateTeamRoleInput | UpdateTeamRoleOutput |
| DELETE | `/v2/organizations/{orgId}/teams/{teamId}/roles/{roleId}` | Delete an organization team role | x-cal-secret-key, x-cal-client-id, orgId, | - | DeleteTeamRoleOutput |
| POST | `/v2/organizations/{orgId}/teams/{teamId}/roles/{roleId}/permissions` | Add permissions to an organization team role (singl | x-cal-secret-key, x-cal-client-id, orgId, | CreateTeamRolePermissionsInput | GetTeamRolePermissionsOutput |
| GET | `/v2/organizations/{orgId}/teams/{teamId}/roles/{roleId}/permissions` | List permissions for an organization team role | x-cal-secret-key, x-cal-client-id, orgId, | - | GetTeamRolePermissionsOutput |
| PUT | `/v2/organizations/{orgId}/teams/{teamId}/roles/{roleId}/permissions` | Replace all permissions for an organization team ro | x-cal-secret-key, x-cal-client-id, orgId, | CreateTeamRolePermissionsInput | GetTeamRolePermissionsOutput |
| DELETE | `/v2/organizations/{orgId}/teams/{teamId}/roles/{roleId}/permissions` | Remove multiple permissions from an organization te | x-cal-secret-key, x-cal-client-id, orgId, | - | - |
| DELETE | `/v2/organizations/{orgId}/teams/{teamId}/roles/{roleId}/permissions/{permission}` | Remove a permission from an organization team role | x-cal-secret-key, x-cal-client-id, orgId, | - | - |
| GET | `/v2/organizations/{orgId}/teams/{teamId}/routing-forms` | Get team routing forms | orgId, teamId, skip, take, sortCreatedAt, | - | GetRoutingFormsOutput |
| GET | `/v2/organizations/{orgId}/teams/{teamId}/routing-forms/{routingFormId}/responses` | Get organization team routing form responses | routingFormId, orgId, teamId, skip, take, | - | GetRoutingFormResponsesOutput |
| POST | `/v2/organizations/{orgId}/teams/{teamId}/routing-forms/{routingFormId}/responses` | Create routing form response and get available slot | orgId, teamId, routingFormId, start, end, | - | CreateRoutingFormResponseOutput |
| PATCH | `/v2/organizations/{orgId}/teams/{teamId}/routing-forms/{routingFormId}/responses/{responseId}` | Update routing form response | teamId, routingFormId, responseId, orgId | UpdateRoutingFormResponseInput | UpdateRoutingFormResponseOutput |
| GET | `/v2/organizations/{orgId}/teams/{teamId}/schedules` | Get all team member schedules | x-cal-secret-key, x-cal-client-id, orgId, | - | GetSchedulesOutput_2024_06_11 |
| GET | `/v2/organizations/{orgId}/teams/{teamId}/stripe/connect` | Get Stripe connect URL for a team | teamId, orgId, returnTo, onErrorReturnTo | - | StripConnectOutputResponseDto |
| GET | `/v2/organizations/{orgId}/teams/{teamId}/stripe/check` | Check team Stripe connection | teamId, orgId | - | StripCredentialsCheckOutputResponseDto |
| GET | `/v2/organizations/{orgId}/teams/{teamId}/stripe/save` | Save Stripe credentials | state, code, teamId, orgId | - | StripCredentialsSaveOutputResponseDto |
| GET | `/v2/organizations/{orgId}/teams/{teamId}/users/{userId}/schedules` | Get schedules of a team member | x-cal-secret-key, x-cal-client-id, orgId, | - | GetSchedulesOutput_2024_06_11 |
| GET | `/v2/organizations/{orgId}/teams/{teamId}/workflows` | Get organization team workflows | x-cal-secret-key, x-cal-client-id, orgId, | - | GetEventTypeWorkflowsOutput |
| POST | `/v2/organizations/{orgId}/teams/{teamId}/workflows` | Create organization team workflow for event-types | x-cal-secret-key, x-cal-client-id, teamId | CreateEventTypeWorkflowDto | GetEventTypeWorkflowOutput |
| GET | `/v2/organizations/{orgId}/teams/{teamId}/workflows/routing-form` | Get organization team routing form workflows | x-cal-secret-key, x-cal-client-id, orgId, | - | GetRoutingFormWorkflowsOutput |
| POST | `/v2/organizations/{orgId}/teams/{teamId}/workflows/routing-form` | Create organization team workflow for routing-forms | x-cal-secret-key, x-cal-client-id, teamId | CreateFormWorkflowDto | GetRoutingFormWorkflowOutput |
| GET | `/v2/organizations/{orgId}/teams/{teamId}/workflows/{workflowId}` | Get organization team workflow | x-cal-secret-key, x-cal-client-id, teamId | - | GetEventTypeWorkflowOutput |
| PATCH | `/v2/organizations/{orgId}/teams/{teamId}/workflows/{workflowId}` | Update organization team workflow | x-cal-secret-key, x-cal-client-id, teamId | UpdateEventTypeWorkflowDto | GetEventTypeWorkflowOutput |
| DELETE | `/v2/organizations/{orgId}/teams/{teamId}/workflows/{workflowId}` | Delete organization team workflow | x-cal-secret-key, x-cal-client-id, teamId | - | - |
| GET | `/v2/organizations/{orgId}/teams/{teamId}/workflows/{workflowId}/routing-form` | Get organization team routing form workflow | x-cal-secret-key, x-cal-client-id, teamId | - | GetRoutingFormWorkflowOutput |
| PATCH | `/v2/organizations/{orgId}/teams/{teamId}/workflows/{workflowId}/routing-form` | Update organization routing form team workflow | x-cal-secret-key, x-cal-client-id, teamId | UpdateFormWorkflowDto | GetRoutingFormWorkflowOutput |
| DELETE | `/v2/organizations/{orgId}/teams/{teamId}/workflows/{workflowId}/routing-form` | Delete organization team routing-form workflow | x-cal-secret-key, x-cal-client-id, teamId | - | - |
| GET | `/v2/organizations/{orgId}/users` | Get all users | x-cal-secret-key, x-cal-client-id, orgId, | - | GetOrganizationUsersResponseDTO |
| POST | `/v2/organizations/{orgId}/users` | Create a user | x-cal-secret-key, x-cal-client-id, orgId | CreateOrganizationUserInput | GetOrganizationUserOutput |
| PATCH | `/v2/organizations/{orgId}/users/{userId}` | Update a user | x-cal-secret-key, x-cal-client-id, orgId, | UpdateOrganizationUserInput | GetOrganizationUserOutput |
| DELETE | `/v2/organizations/{orgId}/users/{userId}` | Delete a user | x-cal-secret-key, x-cal-client-id, orgId, | - | GetOrganizationUserOutput |
| GET | `/v2/organizations/{orgId}/users/{userId}/bookings` | Get all bookings for an organization user | x-cal-secret-key, x-cal-client-id, orgId, | - | - |
| GET | `/v2/organizations/{orgId}/users/{userId}/conferencing` | List conferencing apps of an organization user | x-cal-secret-key, x-cal-client-id, userId | - | ConferencingAppsWithDefaultOutputResponseDto |
| POST | `/v2/organizations/{orgId}/users/{userId}/conferencing/default` | Set the default conferencing app for an organizatio | x-cal-secret-key, x-cal-client-id, userId | SetDefaultConferencingAppInput | SetDefaultConferencingAppOutputResponseDto |
| GET | `/v2/organizations/{orgId}/users/{userId}/ooo` | Get all out-of-office entries for a user | x-cal-secret-key, x-cal-client-id, userId | - | UserOoosOutputResponseDto |
| POST | `/v2/organizations/{orgId}/users/{userId}/ooo` | Create an out-of-office entry for a user | x-cal-secret-key, x-cal-client-id, userId | CreateOutOfOfficeEntryDto | UserOooOutputResponseDto |
| PATCH | `/v2/organizations/{orgId}/users/{userId}/ooo/{oooId}` | Update an out-of-office entry for a user | x-cal-secret-key, x-cal-client-id, userId | UpdateOutOfOfficeEntryDto | UserOooOutputResponseDto |
| DELETE | `/v2/organizations/{orgId}/users/{userId}/ooo/{oooId}` | Delete an out-of-office entry for a user | x-cal-secret-key, x-cal-client-id, oooId, | - | UserOooOutputResponseDto |
| GET | `/v2/organizations/{orgId}/ooo` | Get all out-of-office entries for organization user | x-cal-secret-key, x-cal-client-id, orgId, | - | UserOoosOutputResponseDto |
| POST | `/v2/organizations/{orgId}/users/{userId}/schedules` | Create a schedule | x-cal-secret-key, x-cal-client-id, userId | CreateScheduleInput_2024_06_11 | CreateScheduleOutput_2024_06_11 |
| GET | `/v2/organizations/{orgId}/users/{userId}/schedules` | Get all schedules | x-cal-secret-key, x-cal-client-id, userId | - | GetSchedulesOutput_2024_06_11 |
| GET | `/v2/organizations/{orgId}/users/{userId}/schedules/{scheduleId}` | Get a schedule | x-cal-secret-key, x-cal-client-id, userId | - | GetScheduleOutput_2024_06_11 |
| PATCH | `/v2/organizations/{orgId}/users/{userId}/schedules/{scheduleId}` | Update a schedule | x-cal-secret-key, x-cal-client-id, userId | UpdateScheduleInput_2024_06_11 | UpdateScheduleOutput_2024_06_11 |
| DELETE | `/v2/organizations/{orgId}/users/{userId}/schedules/{scheduleId}` | Delete a schedule | x-cal-secret-key, x-cal-client-id, userId | - | DeleteScheduleOutput_2024_06_11 |
| GET | `/v2/organizations/{orgId}/webhooks` | Get all webhooks | x-cal-secret-key, x-cal-client-id, orgId, | - | TeamWebhooksOutputResponseDto |
| POST | `/v2/organizations/{orgId}/webhooks` | Create a webhook | x-cal-secret-key, x-cal-client-id, orgId | CreateWebhookInputDto | TeamWebhookOutputResponseDto |
| GET | `/v2/organizations/{orgId}/webhooks/{webhookId}` | Get a webhook | x-cal-secret-key, x-cal-client-id, webhoo | - | TeamWebhookOutputResponseDto |
| DELETE | `/v2/organizations/{orgId}/webhooks/{webhookId}` | Delete a webhook | x-cal-secret-key, x-cal-client-id, webhoo | - | TeamWebhookOutputResponseDto |
| PATCH | `/v2/organizations/{orgId}/webhooks/{webhookId}` | Update a webhook | x-cal-secret-key, x-cal-client-id, webhoo | UpdateWebhookInputDto | TeamWebhookOutputResponseDto |
| POST | `/v2/organizations/{orgId}/organizations` | Create an organization within an organization | x-cal-secret-key, x-cal-client-id, orgId | CreateOrganizationInput | CreateManagedOrganizationOutput |
| GET | `/v2/organizations/{orgId}/organizations` | Get all organizations within an organization | x-cal-secret-key, x-cal-client-id, orgId, | - | GetManagedOrganizationsOutput |
| GET | `/v2/organizations/{orgId}/organizations/{managedOrganizationId}` | Get an organization within an organization | x-cal-secret-key, x-cal-client-id, manage | - | GetManagedOrganizationOutput |
| PATCH | `/v2/organizations/{orgId}/organizations/{managedOrganizationId}` | Update an organization within an organization | x-cal-secret-key, x-cal-client-id, orgId, | UpdateOrganizationInput | GetManagedOrganizationOutput |
| DELETE | `/v2/organizations/{orgId}/organizations/{managedOrganizationId}` | Delete an organization within an organization | x-cal-secret-key, x-cal-client-id, manage | - | GetManagedOrganizationOutput |
| POST | `/v2/organizations/{orgId}/teams/{teamId}/verified-resources/emails/verification-code/request` | Request email verification code | teamId, orgId | RequestEmailVerificationInput | RequestEmailVerificationOutput |
| POST | `/v2/organizations/{orgId}/teams/{teamId}/verified-resources/phones/verification-code/request` | Request phone number verification code | teamId, orgId | RequestPhoneVerificationInput | RequestPhoneVerificationOutput |
| POST | `/v2/organizations/{orgId}/teams/{teamId}/verified-resources/emails/verification-code/verify` | Verify an email for an org team | teamId, orgId | VerifyEmailInput | TeamVerifiedEmailOutput |
| POST | `/v2/organizations/{orgId}/teams/{teamId}/verified-resources/phones/verification-code/verify` | Verify a phone number for an org team | teamId, orgId | VerifyPhoneInput | TeamVerifiedPhoneOutput |
| GET | `/v2/organizations/{orgId}/teams/{teamId}/verified-resources/emails` | Get list of verified emails of an org team | teamId, take, skip, orgId | - | TeamVerifiedEmailsOutput |
| GET | `/v2/organizations/{orgId}/teams/{teamId}/verified-resources/phones` | Get list of verified phone numbers of an org team | teamId, take, skip, orgId | - | TeamVerifiedPhonesOutput |
| GET | `/v2/organizations/{orgId}/teams/{teamId}/verified-resources/emails/{id}` | Get verified email of an org team by id | id, teamId, orgId | - | TeamVerifiedEmailOutput |
| GET | `/v2/organizations/{orgId}/teams/{teamId}/verified-resources/phones/{id}` | Get verified phone number of an org team by id | teamId, id, orgId | - | TeamVerifiedPhoneOutput |

### TEAMS (37 operations)

| Method | Path | Summary | Key Params | Request | Response |
|--------|------|---------|------------|---------|----------|
| POST | `/v2/teams` | Create a team |  | CreateTeamInput | CreateTeamOutput |
| GET | `/v2/teams` | Get teams |  | - | GetTeamsOutput |
| GET | `/v2/teams/{teamId}` | Get a team | teamId | - | GetTeamOutput |
| PATCH | `/v2/teams/{teamId}` | Update a team | teamId | UpdateOrgTeamDto | UpdateTeamOutput |
| DELETE | `/v2/teams/{teamId}` | Delete a team | teamId | - | OrgTeamOutputResponseDto |
| GET | `/v2/teams/{teamId}/bookings` | Get team bookings | status, attendeeEmail, attendeeName, book | - | GetBookingsOutput_2024_08_13 |
| POST | `/v2/teams/{teamId}/event-types` | Create an event type | teamId | CreateTeamEventTypeInput_2024_06_14 | CreateTeamEventTypeOutput |
| GET | `/v2/teams/{teamId}/event-types` | Get team event types | teamId, eventSlug, hostsLimit, sortCreate | - | GetTeamEventTypesOutput |
| GET | `/v2/teams/{teamId}/event-types/{eventTypeId}` | Get an event type | teamId, eventTypeId | - | GetTeamEventTypeOutput |
| PATCH | `/v2/teams/{teamId}/event-types/{eventTypeId}` | Update a team event type | teamId, eventTypeId | UpdateTeamEventTypeInput_2024_06_14 | UpdateTeamEventTypeOutput |
| DELETE | `/v2/teams/{teamId}/event-types/{eventTypeId}` | Delete a team event type | teamId, eventTypeId | - | DeleteTeamEventTypeOutput |
| POST | `/v2/teams/{teamId}/event-types/{eventTypeId}/create-phone-call` | Create a phone call | teamId, eventTypeId | CreatePhoneCallInput | CreatePhoneCallOutput |
| POST | `/v2/teams/{teamId}/event-types/{eventTypeId}/webhooks` | Create a webhook for a team event type | eventTypeId, teamId | CreateWebhookInputDto | EventTypeWebhookOutputResponseDto |
| GET | `/v2/teams/{teamId}/event-types/{eventTypeId}/webhooks` | Get all webhooks for a team event type | eventTypeId, take, skip, teamId | - | EventTypeWebhooksOutputResponseDto |
| DELETE | `/v2/teams/{teamId}/event-types/{eventTypeId}/webhooks` | Delete all webhooks for a team event type | eventTypeId, teamId | - | DeleteManyWebhooksOutputResponseDto |
| PATCH | `/v2/teams/{teamId}/event-types/{eventTypeId}/webhooks/{webhookId}` | Update a webhook for a team event type | webhookId, eventTypeId, teamId | UpdateWebhookInputDto | EventTypeWebhookOutputResponseDto |
| GET | `/v2/teams/{teamId}/event-types/{eventTypeId}/webhooks/{webhookId}` | Get a webhook for a team event type | webhookId, eventTypeId, teamId | - | EventTypeWebhookOutputResponseDto |
| DELETE | `/v2/teams/{teamId}/event-types/{eventTypeId}/webhooks/{webhookId}` | Delete a webhook for a team event type | webhookId, eventTypeId, teamId | - | EventTypeWebhookOutputResponseDto |
| POST | `/v2/teams/{teamId}/invite` | Create team invite link | teamId | - | CreateInviteOutputDto |
| POST | `/v2/teams/{teamId}/memberships` | Create a membership | teamId | CreateTeamMembershipInput | CreateTeamMembershipOutput |
| GET | `/v2/teams/{teamId}/memberships` | Get all memberships | teamId, take, skip, emails | - | GetTeamMembershipsOutput |
| GET | `/v2/teams/{teamId}/memberships/{membershipId}` | Get a membership | teamId, membershipId | - | GetTeamMembershipOutput |
| PATCH | `/v2/teams/{teamId}/memberships/{membershipId}` | Update membership | teamId, membershipId | UpdateTeamMembershipInput | UpdateTeamMembershipOutput |
| DELETE | `/v2/teams/{teamId}/memberships/{membershipId}` | Delete a membership | teamId, membershipId | - | DeleteTeamMembershipOutput |
| GET | `/v2/teams/{teamId}/schedules` | Get all team member schedules | teamId, take, skip | - | GetSchedulesOutput_2024_06_11 |
| GET | `/v2/teams/{teamId}/users/{userId}/ooo` | Get all out-of-office entries for a team member | teamId, userId, take, skip, sortStart, so | - | UserOoosOutputResponseDto |
| POST | `/v2/teams/{teamId}/users/{userId}/ooo` | Create an out-of-office entry for a team member | teamId, userId | CreateOutOfOfficeEntryDto | UserOooOutputResponseDto |
| PATCH | `/v2/teams/{teamId}/users/{userId}/ooo/{oooId}` | Update an out-of-office entry for a team member | teamId, userId, oooId | UpdateOutOfOfficeEntryDto | UserOooOutputResponseDto |
| DELETE | `/v2/teams/{teamId}/users/{userId}/ooo/{oooId}` | Delete an out-of-office entry for a team member | teamId, oooId | - | UserOooOutputResponseDto |
| POST | `/v2/teams/{teamId}/verified-resources/emails/verification-code/request` | Request email verification code | teamId | RequestEmailVerificationInput | RequestEmailVerificationOutput |
| POST | `/v2/teams/{teamId}/verified-resources/phones/verification-code/request` | Request phone number verification code | teamId | RequestPhoneVerificationInput | RequestPhoneVerificationOutput |
| POST | `/v2/teams/{teamId}/verified-resources/emails/verification-code/verify` | Verify an email for a team | teamId | VerifyEmailInput | TeamVerifiedEmailOutput |
| POST | `/v2/teams/{teamId}/verified-resources/phones/verification-code/verify` | Verify a phone number for an org team | teamId | VerifyPhoneInput | TeamVerifiedPhoneOutput |
| GET | `/v2/teams/{teamId}/verified-resources/emails` | Get list of verified emails of a team | teamId, take, skip | - | TeamVerifiedEmailsOutput |
| GET | `/v2/teams/{teamId}/verified-resources/phones` | Get list of verified phone numbers of a team | teamId, take, skip | - | TeamVerifiedPhonesOutput |
| GET | `/v2/teams/{teamId}/verified-resources/emails/{id}` | Get verified email of a team by id | id, teamId | - | TeamVerifiedEmailOutput |
| GET | `/v2/teams/{teamId}/verified-resources/phones/{id}` | Get verified phone number of a team by id | teamId, id | - | TeamVerifiedPhoneOutput |

### BOOKINGS (26 operations)

| Method | Path | Summary | Key Params | Request | Response |
|--------|------|---------|------------|---------|----------|
| POST | `/v2/bookings` | Create a booking | x-cal-secret-key, x-cal-client-id | - | CreateBookingOutput_2024_08_13 |
| GET | `/v2/bookings` | Get all bookings | status, attendeeEmail, attendeeName, book | - | GetBookingsOutput_2026_05_01 |
| GET | `/v2/bookings/by-seat/{seatUid}` | Get a booking by seat UID | seatUid, x-cal-secret-key, x-cal-client-i | - | GetBookingOutput_2024_08_13 |
| GET | `/v2/bookings/{bookingUid}` | Get a booking | bookingUid, x-cal-secret-key, x-cal-clien | - | GetBookingOutput_2024_08_13 |
| GET | `/v2/bookings/{bookingUid}/recordings` | Get all the recordings for the booking | bookingUid | - | GetBookingRecordingsOutput |
| GET | `/v2/bookings/{bookingUid}/transcripts` | Get Cal Video real time transcript download links f | bookingUid | - | GetBookingTranscriptsOutput |
| POST | `/v2/bookings/{bookingUid}/reschedule` | Reschedule a booking | bookingUid, x-cal-secret-key, x-cal-clien | - | RescheduleBookingOutput_2024_08_13 |
| POST | `/v2/bookings/{bookingUid}/cancel` | Cancel a booking | bookingUid, x-cal-secret-key, x-cal-clien | - | CancelBookingOutput_2024_08_13 |
| POST | `/v2/bookings/{bookingUid}/mark-absent` | Mark a booking absence | bookingUid | MarkAbsentBookingInput_2024_08_13 | MarkAbsentBookingOutput_2024_08_13 |
| POST | `/v2/bookings/{bookingUid}/reassign` | Reassign a booking to auto-selected host | bookingUid | - | ReassignBookingOutput_2024_08_13 |
| POST | `/v2/bookings/{bookingUid}/reassign/{userId}` | Reassign a booking to a specific host | bookingUid, userId | ReassignToUserBookingInput_2024_08_13 | ReassignBookingOutput_2024_08_13 |
| POST | `/v2/bookings/{bookingUid}/confirm` | Confirm a booking | bookingUid | - | GetBookingOutput_2024_08_13 |
| POST | `/v2/bookings/{bookingUid}/decline` | Decline a booking | bookingUid | DeclineBookingInput_2024_08_13 | GetBookingOutput_2024_08_13 |
| POST | `/v2/bookings/{bookingUid}/request-reschedule` | Request to reschedule a booking | bookingUid | RequestRescheduleInput_2024_08_13 | RequestRescheduleOutput_2024_08_13 |
| GET | `/v2/bookings/{bookingUid}/calendar-links` | Get 'Add to Calendar' links for a booking | bookingUid | - | CalendarLinksOutput_2024_08_13 |
| GET | `/v2/bookings/{bookingUid}/references` | Get booking references | bookingUid, type | - | BookingReferencesOutput_2024_08_13 |
| GET | `/v2/bookings/{bookingUid}/conferencing-sessions` | Get Video Meeting Sessions. Only supported for Cal  | bookingUid | - | GetBookingVideoSessionsOutput |
| PATCH | `/v2/bookings/{bookingUid}/location` | Update booking location for an existing booking | bookingUid | UpdateBookingLocationInput_2024_08_13 | UpdateBookingLocationOutput_2024_08_13 |
| POST | `/v2/bookings/verification/email/send-code` | Send email verification code |  | SendVerificationEmailInput | SendVerificationEmailOutput |
| GET | `/v2/bookings/verification/email/check` | Check if email verification is required | email, userSessionEmail | - | - |
| POST | `/v2/bookings/verification/email/verify-code` | Verify email with code |  | VerifyEmailCodeInput | VerifyEmailCodeOutput |
| GET | `/v2/bookings/{bookingUid}/attendees` | Get all attendees for a booking | bookingUid | - | GetBookingAttendeesOutput_2024_08_13 |
| POST | `/v2/bookings/{bookingUid}/attendees` | Add an attendee to a booking | bookingUid | AddAttendeeInput_2024_08_13 | AddAttendeeOutput_2024_08_13 |
| GET | `/v2/bookings/{bookingUid}/attendees/{attendeeId}` | Get a specific attendee for a booking | bookingUid, attendeeId | - | GetBookingAttendeeOutput_2024_08_13 |
| POST | `/v2/bookings/{bookingUid}/guests` | Add guests to an existing booking | bookingUid | AddGuestsInput_2024_08_13 | AddGuestsOutput_2024_08_13 |
| GET | `/v2/bookings/{bookingUid}/routing-trace` | Get the routing trace for a booking | bookingUid | - | GetBookingRoutingTraceOutput_2024_08_13 |

### EVENT_TYPES (18 operations)

| Method | Path | Summary | Key Params | Request | Response |
|--------|------|---------|------------|---------|----------|
| POST | `/v2/event-types` | Create an event type |  | CreateEventTypeInput_2024_06_14 | CreateEventTypeOutput_2024_06_14 |
| GET | `/v2/event-types` | Get all event types | username, eventSlug, usernames, orgSlug,  | - | GetEventTypesOutput_2024_06_14 |
| GET | `/v2/event-types/{eventTypeId}/history` | Get event type history | eventTypeId, limit, cursor | - | GetEventTypeHistoryOutput_2024_06_14 |
| GET | `/v2/event-types/{eventTypeId}/scheduling-config` | Get scheduling configuration | eventTypeId | - | GetSchedulingConfigOutput |
| GET | `/v2/event-types/{eventTypeId}/crm-sync-errors` | List CRM sync errors for an event type | eventTypeId, appSlug, includeDismissed, c | - | GetCrmSyncErrorsOutput_2024_06_14 |
| GET | `/v2/event-types/{eventTypeId}` | Get an event type | eventTypeId | - | GetEventTypeOutput_2024_06_14 |
| PATCH | `/v2/event-types/{eventTypeId}` | Update an event type | eventTypeId | UpdateEventTypeInput_2024_06_14 | UpdateEventTypeOutput_2024_06_14 |
| DELETE | `/v2/event-types/{eventTypeId}` | Delete an event type | eventTypeId | - | DeleteEventTypeOutput_2024_06_14 |
| POST | `/v2/event-types/{eventTypeId}/webhooks` | Create a webhook | eventTypeId | CreateWebhookInputDto | EventTypeWebhookOutputResponseDto |
| GET | `/v2/event-types/{eventTypeId}/webhooks` | Get all webhooks | eventTypeId, take, skip | - | EventTypeWebhooksOutputResponseDto |
| DELETE | `/v2/event-types/{eventTypeId}/webhooks` | Delete all webhooks | eventTypeId | - | DeleteManyWebhooksOutputResponseDto |
| PATCH | `/v2/event-types/{eventTypeId}/webhooks/{webhookId}` | Update a webhook | webhookId, eventTypeId | UpdateWebhookInputDto | EventTypeWebhookOutputResponseDto |
| GET | `/v2/event-types/{eventTypeId}/webhooks/{webhookId}` | Get a webhook | webhookId, eventTypeId | - | EventTypeWebhookOutputResponseDto |
| DELETE | `/v2/event-types/{eventTypeId}/webhooks/{webhookId}` | Delete a webhook | webhookId, eventTypeId | - | EventTypeWebhookOutputResponseDto |
| POST | `/v2/event-types/{eventTypeId}/private-links` | Create a private link for an event type | eventTypeId | CreatePrivateLinkInput | CreatePrivateLinkOutput |
| GET | `/v2/event-types/{eventTypeId}/private-links` | Get all private links for an event type | eventTypeId | - | GetPrivateLinksOutput |
| PATCH | `/v2/event-types/{eventTypeId}/private-links/{linkId}` | Update a private link for an event type | eventTypeId, linkId | UpdatePrivateLinkBody | UpdatePrivateLinkOutput |
| DELETE | `/v2/event-types/{eventTypeId}/private-links/{linkId}` | Delete a private link for an event type | eventTypeId, linkId | - | DeletePrivateLinkOutput |

### OAUTH_CLIENTS (17 operations)

| Method | Path | Summary | Key Params | Request | Response |
|--------|------|---------|------------|---------|----------|
| GET | `/v2/oauth-clients/{clientId}/users` | Get all managed users | x-cal-secret-key, clientId, limit, offset | - | GetManagedUsersOutput |
| POST | `/v2/oauth-clients/{clientId}/users` | Create a managed user | x-cal-secret-key, clientId | CreateManagedUserInput | CreateManagedUserOutput |
| GET | `/v2/oauth-clients/{clientId}/users/{userId}` | Get a managed user | x-cal-secret-key, clientId, userId | - | GetManagedUserOutput |
| PATCH | `/v2/oauth-clients/{clientId}/users/{userId}` | Update a managed user | x-cal-secret-key, clientId, userId | UpdateManagedUserInput | GetManagedUserOutput |
| DELETE | `/v2/oauth-clients/{clientId}/users/{userId}` | Delete a managed user | x-cal-secret-key, clientId, userId | - | GetManagedUserOutput |
| POST | `/v2/oauth-clients/{clientId}/users/{userId}/force-refresh` | Force refresh tokens | x-cal-secret-key, userId, clientId | - | KeysResponseDto |
| POST | `/v2/oauth-clients/{clientId}/webhooks` | Create a webhook | x-cal-secret-key, clientId | CreateWebhookInputDto | OAuthClientWebhookOutputResponseDto |
| GET | `/v2/oauth-clients/{clientId}/webhooks` | Get all webhooks | x-cal-secret-key, clientId, take, skip | - | OAuthClientWebhooksOutputResponseDto |
| DELETE | `/v2/oauth-clients/{clientId}/webhooks` | Delete all webhooks | x-cal-secret-key, clientId | - | DeleteManyWebhooksOutputResponseDto |
| PATCH | `/v2/oauth-clients/{clientId}/webhooks/{webhookId}` | Update a webhook | x-cal-secret-key, webhookId, clientId | UpdateWebhookInputDto | OAuthClientWebhookOutputResponseDto |
| GET | `/v2/oauth-clients/{clientId}/webhooks/{webhookId}` | Get a webhook | x-cal-secret-key, webhookId, clientId | - | OAuthClientWebhookOutputResponseDto |
| DELETE | `/v2/oauth-clients/{clientId}/webhooks/{webhookId}` | Delete a webhook | x-cal-secret-key, webhookId, clientId | - | OAuthClientWebhookOutputResponseDto |
| POST | `/v2/oauth-clients` | Create an OAuth client |  | CreateOAuthClientInput | CreateOAuthClientResponseDto |
| GET | `/v2/oauth-clients` | Get all OAuth clients |  | - | GetOAuthClientsResponseDto |
| GET | `/v2/oauth-clients/{clientId}` | Get an OAuth client | clientId | - | GetOAuthClientResponseDto |
| PATCH | `/v2/oauth-clients/{clientId}` | Update an OAuth client | clientId | UpdateOAuthClientInput | GetOAuthClientResponseDto |
| DELETE | `/v2/oauth-clients/{clientId}` | Delete an OAuth client | clientId | - | GetOAuthClientResponseDto |

### CALENDARS (11 operations)

| Method | Path | Summary | Key Params | Request | Response |
|--------|------|---------|------------|---------|----------|
| GET | `/v2/calendars/{calendar}/event/{eventUid}` | Get meeting details from calendar | calendar, eventUid | - | GetUnifiedCalendarEventOutput |
| PATCH | `/v2/calendars/{calendar}/events/{eventUid}` | Update meeting details in calendar | calendar, eventUid | UpdateUnifiedCalendarEventInput | GetUnifiedCalendarEventOutput |
| POST | `/v2/calendars/ics-feed/save` | Save an ICS feed |  | CreateIcsFeedInputDto | CreateIcsFeedOutputResponseDto |
| GET | `/v2/calendars/ics-feed/check` | Check an ICS feed |  | - | - |
| GET | `/v2/calendars/busy-times` | Get busy times | loggedInUsersTz, timeZone, dateFrom, date | - | GetBusyTimesOutput |
| GET | `/v2/calendars` | Get all calendars |  | - | ConnectedCalendarsOutput |
| GET | `/v2/calendars/{calendar}/connect` | Get OAuth connect URL | calendar, isDryRun, redir | - | - |
| GET | `/v2/calendars/{calendar}/save` | Save Google or Outlook calendar credentials | state, code, calendar | - | - |
| POST | `/v2/calendars/{calendar}/credentials` | Save Apple calendar credentials | calendar | CreateCalendarCredentialsInput | - |
| GET | `/v2/calendars/{calendar}/check` | Check a calendar connection | calendar | - | - |
| POST | `/v2/calendars/{calendar}/disconnect` | Disconnect a calendar | calendar | DeleteCalendarCredentialsInputBodyDto | DeletedCalendarCredentialsOutputResponseDto |

### INSIGHTS (10 operations)

| Method | Path | Summary | Key Params | Request | Response |
|--------|------|---------|------------|---------|----------|
| POST | `/v2/insights/bookings/kpi-stats` | Get booking KPI stats |  | BookingInsightsInput | GetBookingKpiStatsOutput |
| POST | `/v2/insights/bookings/event-trends` | Get booking event trends |  | BookingInsightsInput | GetBookingEventTrendsOutput |
| POST | `/v2/insights/bookings/average-duration` | Get average booking duration |  | BookingInsightsInput | GetBookingAverageDurationOutput |
| POST | `/v2/insights/bookings/members` | Get booking member stats |  | BookingInsightsInput | GetBookingMemberStatsOutput |
| POST | `/v2/insights/routings/forms-by-status` | Get routing forms by status |  | RoutingInsightsBaseInput | GetInsightsRoutingFormsByStatusOutput |
| POST | `/v2/insights/routings/form-responses` | Get routing form responses |  | RoutingInsightsPaginatedInput | GetInsightsRoutingFormResponsesOutput |
| POST | `/v2/insights/routings/form-field-options` | Get routing form field options |  | RoutingFormFieldsInput | GetInsightsRoutingFormFieldOptionsOutput |
| POST | `/v2/insights/routings/form-response-headers` | Get routing form response headers |  | RoutingFormFieldsInput | GetInsightsRoutingFormHeadersOutput |
| POST | `/v2/insights/routings/failed-bookings-by-field` | Get failed bookings by routing field |  | RoutingInsightsBaseInput | GetInsightsRoutingFailedBookingsByFieldOutput |
| POST | `/v2/insights/routings/routed-to-per-period` | Get routed-to users per period |  | RoutedToPerPeriodInput | GetInsightsRoutingRoutedToPerPeriodOutput |

### ME (9 operations)

| Method | Path | Summary | Key Params | Request | Response |
|--------|------|---------|------------|---------|----------|
| GET | `/v2/me` | Get my profile |  | - | GetMeOutput |
| PATCH | `/v2/me` | Update my profile |  | UpdateManagedUserInput | UpdateMeOutput |
| GET | `/v2/me/booking-limits` | Get my booking limits |  | - | GetBookingLimitsOutput |
| PATCH | `/v2/me/booking-limits` | Update my booking limits |  | UpdateBookingLimitsInput | UpdateBookingLimitsOutput |
| DELETE | `/v2/me/booking-limits` | Clear my booking limits |  | - | - |
| GET | `/v2/me/ooo` | Get all out-of-office entries for the authenticated | take, skip, sortStart, sortEnd | - | UserOoosOutputResponseDto |
| POST | `/v2/me/ooo` | Create an out-of-office entry for the authenticated |  | CreateOutOfOfficeEntryDto | UserOooOutputResponseDto |
| PATCH | `/v2/me/ooo/{oooId}` | Update an out-of-office entry for the authenticated | oooId | UpdateOutOfOfficeEntryDto | UserOooOutputResponseDto |
| DELETE | `/v2/me/ooo/{oooId}` | Delete an out-of-office entry for the authenticated | oooId | - | UserOooOutputResponseDto |

### VERIFIED_RESOURCES (8 operations)

| Method | Path | Summary | Key Params | Request | Response |
|--------|------|---------|------------|---------|----------|
| POST | `/v2/verified-resources/emails/verification-code/request` | Request email verification code |  | RequestEmailVerificationInput | RequestEmailVerificationOutput |
| POST | `/v2/verified-resources/phones/verification-code/request` | Request phone number verification code |  | RequestPhoneVerificationInput | RequestPhoneVerificationOutput |
| POST | `/v2/verified-resources/emails/verification-code/verify` | Verify an email |  | VerifyEmailInput | UserVerifiedEmailOutput |
| POST | `/v2/verified-resources/phones/verification-code/verify` | Verify a phone number |  | VerifyPhoneInput | UserVerifiedPhoneOutput |
| GET | `/v2/verified-resources/emails` | Get list of verified emails | take, skip | - | UserVerifiedEmailsOutput |
| GET | `/v2/verified-resources/phones` | Get list of verified phone numbers | take, skip | - | UserVerifiedPhonesOutput |
| GET | `/v2/verified-resources/emails/{id}` | Get verified email by id | id | - | UserVerifiedEmailOutput |
| GET | `/v2/verified-resources/phones/{id}` | Get verified phone number by id | id | - | UserVerifiedPhoneOutput |

### CONFERENCING (7 operations)

| Method | Path | Summary | Key Params | Request | Response |
|--------|------|---------|------------|---------|----------|
| POST | `/v2/conferencing/{app}/connect` | Connect your conferencing application | app | - | ConferencingAppOutputResponseDto |
| GET | `/v2/conferencing/{app}/oauth/auth-url` | Get OAuth conferencing app auth URL | app, returnTo, onErrorReturnTo | - | GetConferencingAppsOauthUrlResponseDto |
| GET | `/v2/conferencing/{app}/oauth/callback` | Conferencing app OAuth callback | state, app, code | - | - |
| GET | `/v2/conferencing` | List your conferencing applications |  | - | ConferencingAppsOutputResponseDto |
| POST | `/v2/conferencing/{app}/default` | Set your default conferencing application | app | - | SetDefaultConferencingAppOutputResponseDto |
| GET | `/v2/conferencing/default` | Get your default conferencing application |  | - | GetDefaultConferencingAppOutputResponseDto |
| DELETE | `/v2/conferencing/{app}/disconnect` | Disconnect your conferencing application | app | - | DisconnectConferencingAppOutputResponseDto |

### SCHEDULES (6 operations)

| Method | Path | Summary | Key Params | Request | Response |
|--------|------|---------|------------|---------|----------|
| POST | `/v2/schedules` | Create a schedule |  | CreateScheduleInput_2024_06_11 | CreateScheduleOutput_2024_06_11 |
| GET | `/v2/schedules` | Get all schedules |  | - | GetSchedulesOutput_2024_06_11 |
| GET | `/v2/schedules/default` | Get default schedule |  | - | GetDefaultScheduleOutput_2024_06_11 |
| GET | `/v2/schedules/{scheduleId}` | Get a schedule | scheduleId | - | GetScheduleOutput_2024_06_11 |
| PATCH | `/v2/schedules/{scheduleId}` | Update a schedule | scheduleId | UpdateScheduleInput_2024_06_11 | UpdateScheduleOutput_2024_06_11 |
| DELETE | `/v2/schedules/{scheduleId}` | Delete a schedule | scheduleId | - | DeleteScheduleOutput_2024_06_11 |

### SLOTS (5 operations)

| Method | Path | Summary | Key Params | Request | Response |
|--------|------|---------|------------|---------|----------|
| GET | `/v2/slots` | Get available time slots for an event type | bookingUidToReschedule, start, end, organ | - | - |
| POST | `/v2/slots/reservations` | Reserve a slot | x-cal-client-id | ReserveSlotInput_2024_09_04 | ReserveSlotOutputResponse_2024_09_04 |
| GET | `/v2/slots/reservations/{uid}` | Get reserved slot | uid | - | GetReservedSlotOutput_2024_09_04 |
| PATCH | `/v2/slots/reservations/{uid}` | Update a reserved slot | uid | ReserveSlotInput_2024_09_04 | ReserveSlotOutputResponse_2024_09_04 |
| DELETE | `/v2/slots/reservations/{uid}` | Delete a reserved slot | uid | - | - |

### WEBHOOKS (5 operations)

| Method | Path | Summary | Key Params | Request | Response |
|--------|------|---------|------------|---------|----------|
| POST | `/v2/webhooks` | Create a webhook |  | CreateWebhookInputDto | UserWebhookOutputResponseDto |
| GET | `/v2/webhooks` | Get all webhooks | take, skip | - | UserWebhooksOutputResponseDto |
| PATCH | `/v2/webhooks/{webhookId}` | Update a webhook | webhookId | UpdateWebhookInputDto | UserWebhookOutputResponseDto |
| GET | `/v2/webhooks/{webhookId}` | Get a webhook | webhookId | - | UserWebhookOutputResponseDto |
| DELETE | `/v2/webhooks/{webhookId}` | Delete a webhook | webhookId | - | UserWebhookOutputResponseDto |

### STRIPE (3 operations)

| Method | Path | Summary | Key Params | Request | Response |
|--------|------|---------|------------|---------|----------|
| GET | `/v2/stripe/connect` | Get Stripe connect URL |  | - | StripConnectOutputResponseDto |
| GET | `/v2/stripe/save` | Save Stripe credentials | state, code | - | StripCredentialsSaveOutputResponseDto |
| GET | `/v2/stripe/check` | Check Stripe connection |  | - | StripCredentialsCheckOutputResponseDto |

### CREDITS (2 operations)

| Method | Path | Summary | Key Params | Request | Response |
|--------|------|---------|------------|---------|----------|
| GET | `/v2/credits/available` | Check available credits |  | - | - |
| POST | `/v2/credits/charge` | Charge credits |  | ChargeCreditsInput | - |

### NOTIFICATIONS (2 operations)

| Method | Path | Summary | Key Params | Request | Response |
|--------|------|---------|------------|---------|----------|
| POST | `/v2/notifications/subscriptions/app-push` | Register an app push subscription |  | RegisterAppPushSubscriptionInput | AppPushSubscriptionResponseDto |
| DELETE | `/v2/notifications/subscriptions/app-push` | Remove an app push subscription |  | RemoveAppPushSubscriptionInput | RemoveAppPushSubscriptionResponseDto |

### AUTH (2 operations)

| Method | Path | Summary | Key Params | Request | Response |
|--------|------|---------|------------|---------|----------|
| GET | `/v2/auth/oauth2/clients/{clientId}` | Get OAuth2 client | clientId | - | OAuth2ClientResponseDto |
| POST | `/v2/auth/oauth2/token` | Exchange authorization code or refresh token for to |  | - | OAuth2TokensDto |

### SELECTED_CALENDARS (2 operations)

| Method | Path | Summary | Key Params | Request | Response |
|--------|------|---------|------------|---------|----------|
| POST | `/v2/selected-calendars` | Add a selected calendar |  | SelectedCalendarsInputDto | SelectedCalendarOutputResponseDto |
| DELETE | `/v2/selected-calendars` | Delete a selected calendar | integration, externalId, credentialId, de | - | SelectedCalendarOutputResponseDto |

### DESTINATION_CALENDARS (1 operations)

| Method | Path | Summary | Key Params | Request | Response |
|--------|------|---------|------------|---------|----------|
| PUT | `/v2/destination-calendars` | Update destination calendars |  | DestinationCalendarsInputBodyDto | DestinationCalendarsOutputResponseDto |

### OAUTH (1 operations)

| Method | Path | Summary | Key Params | Request | Response |
|--------|------|---------|------------|---------|----------|
| POST | `/v2/oauth/{clientId}/refresh` | Refresh managed user tokens | clientId, x-cal-secret-key | RefreshTokenInput | KeysResponseDto |

### ROUTING_FORMS (1 operations)

| Method | Path | Summary | Key Params | Request | Response |
|--------|------|---------|------------|---------|----------|
| POST | `/v2/routing-forms/{routingFormId}/calculate-slots` | Calculate slots based on routing form response | start, end, timeZone, duration, format, b | - | ResponseSlotsOutput |

### API_KEYS (1 operations)

| Method | Path | Summary | Key Params | Request | Response |
|--------|------|---------|------------|---------|----------|
| POST | `/v2/api-keys/refresh` | Refresh API Key |  | RefreshApiKeyInput | RefreshApiKeyOutput |

## Response & Request Schemas

**Total Schemas:** 593

**Polymorphic/Complex Schemas (flagged for potential Ruby union types):**

**Key Resource Schemas (high-use):**

## Quirks & Notes

1. **Response Envelope:** Most endpoints return the resource directly, not wrapped
2. **Pagination:** Implemented via `take`/`skip` query params (standard offset pagination)
3. **cal-api-version Header:** Required on 50 endpoints (mostly organization/team/event-type operations)
4. **Polymorphic Bookings:** Booking-related responses may have multiple schema variants
5. **Organization-Heavy:** `/organizations` path has 143 operations (includes team, role, user endpoints)
6. **Error Shape:** Follows standard JSON error pattern (HTTP status codes + error object)
