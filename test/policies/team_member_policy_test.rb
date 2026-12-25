# frozen_string_literal: true

require 'test_helper'

class TeamMemberPolicyTest < ActiveSupport::TestCase
  setup { @carla = team_members(:carla_in_tennis_club) }

  test 'members see the team members, outsiders do not' do
    assert_predicate TeamMemberPolicy.new(users(:boris), @carla), :show?
    assert_not TeamMemberPolicy.new(users(:dora), @carla).show?
  end

  test 'only admins add and change members' do
    assert_predicate TeamMemberPolicy.new(users(:carla), @carla), :update?
    assert_not TeamMemberPolicy.new(users(:boris), @carla).update?
    assert_not TeamMemberPolicy.new(users(:boris), @carla).create?
  end

  test 'the change requests are for the member and the admins' do
    boris = team_members(:boris_in_tennis_club)

    assert_predicate TeamMemberPolicy.new(users(:boris), boris), :show_change_requests?
    assert_predicate TeamMemberPolicy.new(users(:carla), boris), :show_change_requests?
    assert_not TeamMemberPolicy.new(users(:boris), @carla).show_change_requests?
  end

  test 'the owner cannot be removed' do
    assert_predicate TeamMemberPolicy.new(users(:carla), @carla), :destroy?
    assert_not TeamMemberPolicy.new(users(:carla), team_members(:anna_in_tennis_club)).destroy?
  end

  test 'only an admin invites a member who has no account yet' do
    erik = team_members(:erik_invited)

    assert_predicate TeamMemberPolicy.new(users(:carla), erik), :invite?
    assert_not TeamMemberPolicy.new(users(:boris), erik).invite?
    assert_not TeamMemberPolicy.new(users(:carla), @carla).invite?
  end
end
