# frozen_string_literal: true

require 'test_helper'

class TeamOptimizationRulePolicyTest < ActiveSupport::TestCase
  setup do
    @rule = team_optimization_rules(:tennis_club_seats_per_person)
  end

  test 'only an admin may see and change the rules' do
    assert_not TeamOptimizationRulePolicy.new(users(:boris), @rule).show?
    assert_not TeamOptimizationRulePolicy.new(users(:boris), @rule).index?
    assert_predicate TeamOptimizationRulePolicy.new(users(:carla), @rule), :show?
    assert_not TeamOptimizationRulePolicy.new(users(:boris), @rule).update?
  end

  test 'an admin may change and reset the rules' do
    assert_predicate TeamOptimizationRulePolicy.new(users(:carla), @rule), :update?
    assert_predicate TeamOptimizationRulePolicy.new(users(:carla), @rule), :reset?
  end

  test 'an outsider may do nothing' do
    assert_not TeamOptimizationRulePolicy.new(users(:dora), @rule).show?
    assert_not TeamOptimizationRulePolicy.new(users(:dora), @rule).destroy?
  end
end
