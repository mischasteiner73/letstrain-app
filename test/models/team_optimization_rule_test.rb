# frozen_string_literal: true

require 'test_helper'

class TeamOptimizationRuleTest < ActiveSupport::TestCase
  setup do
    @team = teams(:other_team)
  end

  test '.add_standard_rules gives the team every rule with its defaults' do
    TeamOptimizationRule.add_standard_rules(@team)
    rules = @team.team_optimization_rules.ordered.map(&:to_constraint)

    assert_equal [{ 'name' => 'personUnavailable', 'level' => 'hard', 'weight' => 1 },
                  { 'name' => 'personNotDoubleBooked', 'level' => 'hard', 'weight' => 1 },
                  { 'name' => 'seatsPerPerson', 'level' => 'soft', 'weight' => 100 },
                  { 'name' => 'playWithEverybody', 'level' => 'soft', 'weight' => 1, 'tolerance' => 1 },
                  { 'name' => 'spreadOverSeason', 'level' => 'soft', 'weight' => 1, 'tolerance' => 1 }], rules
  end

  test 'a new team gets the standard rules' do
    team = Team.create!(name: 'New Team', user: users(:dora))

    assert_equal OptimizationRule.count, team.team_optimization_rules.count
  end

  test 'the weight must be within the range of the rule' do
    rule = team_optimization_rules(:tennis_club_seats_per_person)
    rule.weight = 1001

    assert_not rule.valid?
    assert_predicate rule.errors[:weight], :present?
  end

  test 'the level can only change when the rule allows it' do
    fixed = team_optimization_rules(:tennis_club_person_not_double_booked)
    fixed.level = 'soft'
    changeable = team_optimization_rules(:tennis_club_person_unavailable)
    changeable.level = 'soft'

    assert_not fixed.valid?
    assert_predicate changeable, :valid?
  end

  test 'a tolerance is only allowed for rules that have one' do
    rule = team_optimization_rules(:tennis_club_seats_per_person)
    rule.tolerance = 2

    assert_not rule.valid?
    assert_predicate team_optimization_rules(:tennis_club_play_with_everybody), :valid?
  end

  test 'a tolerance is limited to 0 to 5' do
    rule = team_optimization_rules(:tennis_club_play_with_everybody)

    assert_predicate rule.tap { |r| r.tolerance = 5 }, :valid?
    assert_not rule.tap { |r| r.tolerance = 6 }.valid?
    assert_not rule.tap { |r| r.tolerance = -1 }.valid?
  end

  test '#reset_to_default restores weight, level and tolerance' do
    rule = team_optimization_rules(:tennis_club_play_with_everybody)
    rule.assign_attributes(weight: 50, tolerance: 0)
    rule.reset_to_default

    assert_equal [1, 1], [rule.weight, rule.tolerance]
  end

  test 'a team can switch a rule on only once' do
    rule = optimization_rules(:seats_per_person)
    duplicate = teams(:tennis_club).team_optimization_rules.new(optimization_rule: rule)

    assert_not duplicate.valid?
  end
end
