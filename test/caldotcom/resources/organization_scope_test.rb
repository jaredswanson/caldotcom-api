# frozen_string_literal: true

require "test_helper"

class OrganizationScopeTest < Minitest::Test
  def setup
    @fake = TestSupport::FakeAdapter.new
    @client = client_with_fake_adapter(@fake)
  end

  def test_attributes_list_uses_take_skip
    @fake.stub_get("/v2/organizations/9/attributes", { status: "success", data: [{ id: "a1" }] })

    result = @client.organizations(9).attributes.list(take: 10).to_a

    assert_equal 1, result.size
    assert_kind_of Caldotcom::Types::Attribute, result.first
  end

  def test_attributes_options_nested_under_attribute_id
    @fake.stub_get("/v2/organizations/9/attributes/a1/options", { status: "success", data: [] })

    @client.organizations(9).attributes.options("a1").list.to_a

    assert_equal "/v2/organizations/9/attributes/a1/options", @fake.last_request.url.path
  end

  def test_attributes_sync_history_uses_limit_cursor
    @fake.stub_get("/v2/organizations/9/attributes/sync-history",
                    { status: "success", data: [{ id: "s1" }],
                      pagination: { nextCursor: nil, hasMore: false } })

    result = @client.organizations(9).attributes.sync_history.to_a

    assert_equal 1, result.size
  end

  def stub_roles_permissions_endpoints
    @fake.stub_get("/v2/organizations/9/roles/r1/permissions", { status: "success", data: [] })
    @fake.stub_post("/v2/organizations/9/roles/r1/permissions", { status: "success", data: nil })
    @fake.stub_put("/v2/organizations/9/roles/r1/permissions", { status: "success", data: nil })
    @fake.stub_delete("/v2/organizations/9/roles/r1/permissions/p1", { status: "success", data: nil })
  end

  def exercise_roles_permissions_triad(perms)
    perms.add(permissions: ["read"])
    perms.replace(permissions: ["read", "write"])
    perms.remove_one("p1")
  end

  def test_roles_permissions_triad
    stub_roles_permissions_endpoints
    perms = @client.organizations(9).roles.permissions("r1")

    assert_empty perms.list
    exercise_roles_permissions_triad(perms)
  end

  def test_roles_permissions_remove_returns_raw_body_no_envelope
    @fake.stub_delete("/v2/organizations/9/roles/r1/permissions", nil, status: 204)

    result = @client.organizations(9).roles.permissions("r1").remove(permissions: ["read"])

    assert_nil result
  end

  def test_teams_arity_overload_under_organization_scope
    org = @client.organizations(9)

    assert_instance_of Caldotcom::Resources::Teams, org.teams
    assert_instance_of Caldotcom::Resources::TeamScope, org.teams(3)
  end

  def test_users_arity_overload_under_organization_scope
    org = @client.organizations(9)

    assert_instance_of Caldotcom::Resources::Users, org.users
    assert_instance_of Caldotcom::Resources::UserScope, org.users(41)
  end

  def test_managed_organizations_reuse_organizations_class_with_deeper_scope
    @fake.stub_get("/v2/organizations/9/organizations", { status: "success", data: [] })

    result = @client.organizations(9).organizations

    assert_instance_of Caldotcom::Resources::Organizations, result
    result.list.to_a
    assert_equal "/v2/organizations/9/organizations", @fake.last_request.url.path
  end

  def test_deep_navigation_within_depth_cap
    @fake.stub_get("/v2/organizations/9/teams/3/event-types/77/private-links", { status: "success", data: [] })

    result = @client.organizations(9).teams(3).event_types.private_links(77).list

    assert_empty result
  end
end
