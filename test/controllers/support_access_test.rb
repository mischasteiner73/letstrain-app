# frozen_string_literal: true

require 'test_helper'

class SupportAccessTest < ActionDispatch::IntegrationTest
  setup do
    @team = teams(:tennis_club)
    @season = seasons(:winter)
    sign_in users(:sven)
  end

  test 'a support admin lists all teams and sees the admin pages of a team' do
    get teams_path

    assert_select '.qa-team-row', Team.count

    [team_path(@team), team_team_members_path(@team), team_seasons_path(@team),
     team_season_training_sessions_path(@team, @season), team_season_plan_path(@team, @season),
     team_season_statistic_path(@team, @season), team_team_optimization_rules_path(@team)].each do |path|
      get path

      assert_response :success, path
    end
  end

  test 'a support admin changes nothing' do
    assert_no_difference ['Season.count', 'TeamMember.count', 'TrainingSession.count'] do
      post team_seasons_path(@team), params: { season: { name: 'New', starts_on: '2027-01-01', ends_on: '2027-03-01' } }
      post team_team_members_path(@team),
           params: { team_member: { firstname: 'A', lastname: 'B', email: 'ab@example.com' } }
      delete team_season_path(@team, @season)
    end
    assert_redirected_to root_path
  end

  test 'a support admin cannot rename the team, run the optimizer or edit seats' do
    patch team_path(@team), params: { team: { name: 'Changed' } }

    assert_not_equal 'Changed', @team.reload.name
    assert_no_difference 'OptimizationRun.count' do
      post team_season_optimization_runs_path(@team, @season)
    end
    patch v1_training_seat_path(training_seats(:winter_first_free_a)),
          params: { team_member_id: team_members(:anna_in_tennis_club).id }

    assert_response :forbidden
    assert_nil training_seats(:winter_first_free_a).reload.team_member_id
  end

  test 'a support admin sees no edit actions' do
    get team_season_path(@team, @season)

    assert_select '.qa-edit-season', 0
    assert_select '.qa-delete-season', 0
  end

  test 'a user outside the team still gets no access' do
    sign_in users(:dora)
    get team_path(@team)

    assert_response :not_found
  end
end
