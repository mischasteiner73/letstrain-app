# frozen_string_literal: true

require 'test_helper'

class SeasonPolicyTest < ActiveSupport::TestCase
  setup { @season = seasons(:winter) }

  test 'members see the season, outsiders do not' do
    assert_predicate SeasonPolicy.new(users(:boris), @season), :show?
    assert_not SeasonPolicy.new(users(:dora), @season).show?
  end

  test 'only admins change a season' do
    assert_predicate SeasonPolicy.new(users(:carla), @season), :update?
    assert_not SeasonPolicy.new(users(:boris), @season).update?
    assert_not SeasonPolicy.new(users(:boris), @season).destroy?
  end

  test 'members see the plan only when it is released, admins always' do
    assert_predicate SeasonPolicy.new(users(:carla), @season), :show_plan?
    assert_not SeasonPolicy.new(users(:boris), @season).show_plan?

    @season.state_released!

    assert_predicate SeasonPolicy.new(users(:boris), @season), :show_plan?
    assert_not SeasonPolicy.new(users(:dora), @season).show_plan?
  end

  test 'an admin releases a locked season and locks a released one' do
    policy = SeasonPolicy.new(users(:carla), @season)

    assert_predicate policy, :release?
    assert_not policy.lock?

    @season.state_released!

    assert_not policy.release?
    assert_predicate policy, :lock?
    assert_not SeasonPolicy.new(users(:boris), @season).lock?
  end
end
