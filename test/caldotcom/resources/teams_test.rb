# frozen_string_literal: true

require "test_helper"

class TeamsTest < Minitest::Test
  def setup
    @fake = TestSupport::FakeAdapter.new
    @client = client_with_fake_adapter(@fake)
  end

  def test_list_returns_typed_teams
    @fake.stub_get("/v2/teams", { status: "success", data: [{ id: 1, name: "Ops" }] })

    result = @client.teams.list(take: 10).to_a

    assert_equal 1, result.size
    assert_kind_of Caldotcom::Types::Team, result.first
  end

  def test_create_posts_body
    @fake.stub_post("/v2/teams", { status: "success", data: { id: 2, name: "Sales" } })

    result = @client.teams.create(name: "Sales")

    assert_equal "Sales", result.name
  end

  def test_scoped_get_hits_member_path
    @fake.stub_get("/v2/teams/42", { status: "success", data: { id: 42, name: "Ops" } })

    result = @client.teams(42).get

    assert_equal 42, result.id
  end

  def test_scoped_update_patches_member_path
    @fake.stub_patch("/v2/teams/42", { status: "success", data: { id: 42, name: "Ops2" } })

    result = @client.teams(42).update(name: "Ops2")

    assert_equal "Ops2", result.name
  end

  def test_scoped_event_types_are_nested_under_team
    @fake.stub_get("/v2/teams/42/event-types", { status: "success", data: [] })

    @client.teams(42).event_types.list.to_a

    assert_equal "/v2/teams/42/event-types", @fake.last_request.url.path
  end

  def test_org_scoped_teams_mine
    @fake.stub_get("/v2/organizations/9/teams/me", { status: "success", data: { id: 3, name: "Mine" } })

    result = @client.organizations(9).teams.mine

    assert_equal "Mine", result.name
  end

  def test_org_scoped_teams_event_types_aggregate
    @fake.stub_get("/v2/organizations/9/teams/event-types", { status: "success", data: [] })

    @client.organizations(9).teams.event_types.list.to_a

    assert_equal "/v2/organizations/9/teams/event-types", @fake.last_request.url.path
  end

  def test_deeply_nested_navigation_reuses_event_types_class
    @fake.stub_get("/v2/organizations/9/teams/3/event-types", { status: "success", data: [] })

    result = @client.organizations(9).teams(3).event_types

    assert_instance_of Caldotcom::Resources::EventTypes, result
    result.list.to_a
    assert_equal "/v2/organizations/9/teams/3/event-types", @fake.last_request.url.path
  end
end
