# frozen_string_literal: true

require 'test_helper'

module Teams
  class TeamOptimizationRulesControllerTest < ActionDispatch::IntegrationTest
    setup do
      @team = teams(:tennis_club)
      @rule = team_optimization_rules(:tennis_club_seats_per_person)
    end

    test '#index and #show, an admin sees the rules' do
      sign_in users(:carla)
      get team_team_optimization_rules_path(@team)

      assert_response :success

      get team_team_optimization_rule_path(@team, @rule)

      assert_response :success
    end

    test '#index and #show, a plain member is turned away' do
      sign_in users(:boris)
      get team_team_optimization_rules_path(@team)

      assert_redirected_to root_path

      get team_team_optimization_rule_path(@team, @rule)

      assert_redirected_to root_path
    end

    test '#update, an admin changes the weight' do
      sign_in users(:carla)
      patch team_team_optimization_rule_path(@team, @rule), params: { team_optimization_rule: { weight: 250 } }

      assert_redirected_to team_team_optimization_rule_path(@team, @rule)
      assert_equal 250, @rule.reload.weight
    end

    test '#update, rejects a weight out of range' do
      sign_in users(:carla)
      patch team_team_optimization_rule_path(@team, @rule), params: { team_optimization_rule: { weight: 5000 } }

      assert_response :unprocessable_content
      assert_equal 100, @rule.reload.weight
    end

    test '#update, a plain member is refused' do
      sign_in users(:boris)
      patch team_team_optimization_rule_path(@team, @rule), params: { team_optimization_rule: { weight: 250 } }

      assert_equal 100, @rule.reload.weight
    end

    test '#destroy and #create, an admin switches a rule off and on again' do
      sign_in users(:carla)

      assert_difference -> { @team.team_optimization_rules.count }, -1 do
        delete team_team_optimization_rule_path(@team, @rule)
      end
      assert_difference -> { @team.team_optimization_rules.count }, 1 do
        post team_team_optimization_rules_path(@team),
             params: { optimization_rule_id: optimization_rules(:seats_per_person).id }
      end
      assert_equal 100, weight_of('seatsPerPerson')
    end

    test '#reset, sets a single rule back to its default' do
      sign_in users(:carla)
      @rule.update!(weight: 7)
      patch reset_team_team_optimization_rule_path(@team, @rule)

      assert_equal 100, @rule.reload.weight
    end

    test '#reset, sets all rules back to their default' do
      sign_in users(:carla)
      @rule.update!(weight: 7)
      team_optimization_rules(:tennis_club_person_unavailable).destroy!
      post reset_team_team_optimization_rules_path(@team)

      assert_equal [1, 100], [weight_of('personUnavailable'), weight_of('seatsPerPerson')]
    end

    def weight_of(name_id)
      @team.team_optimization_rules.joins(:optimization_rule).find_by(optimization_rules: { name_id: })&.weight
    end

    test '#destroy, an outsider can not reach the team' do
      sign_in users(:dora)
      delete team_team_optimization_rule_path(@team, @rule)

      assert_predicate TeamOptimizationRule.where(id: @rule.id), :exists?
    end
  end
end
