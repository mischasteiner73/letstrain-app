# frozen_string_literal: true

require 'test_helper'

class TeamsControllerTest < ActionDispatch::IntegrationTest
  test '#index, redirects a user without a team to the new team form' do
    sign_in users(:dora)
    get teams_path

    assert_redirected_to new_team_path
  end

  test '#index, lists the teams of the user' do
    sign_in users(:anna)
    get teams_path

    assert_response :success
  end

  test '#show, a member sees the team' do
    sign_in users(:boris)
    get team_path(teams(:tennis_club))

    assert_response :success
    assert_select '.qa-feedback a.qa-feedback-link[href=?]', 'mailto:mischa@pia-planer.ch'
  end

  test '#show, a member without a seat still sees the dashboard' do
    sign_in users(:carla)
    get team_path(teams(:tennis_club))

    assert_response :success
  end

  test '#show, is not found for a team of another user' do
    sign_in users(:anna)
    get team_path(teams(:other_team))

    assert_response :not_found
  end

  test '#new and #edit, render the forms for the owner' do
    sign_in users(:anna)
    get new_team_path

    assert_response :success

    get edit_team_path(teams(:tennis_club))

    assert_response :success
  end

  test '#create, makes the user the owner and a member' do
    sign_in users(:dora)

    assert_difference ['Team.count', 'TeamMember.count'], 1 do
      post teams_path, params: { team: { name: 'Doras Team' } }
    end

    team = Team.find_by!(name: 'Doras Team')

    assert_redirected_to team_path(team)
    assert_equal users(:dora), team.user
    assert_equal OptimizationRule.pluck(:id).sort, team.team_optimization_rules.pluck(:optimization_rule_id).sort
  end

  test '#create, renders errors without a name' do
    sign_in users(:dora)

    assert_no_difference 'Team.count' do
      post teams_path, params: { team: { name: '' } }
    end

    assert_response :unprocessable_content
  end

  test '#update, the owner can rename' do
    sign_in users(:anna)
    patch team_path(teams(:tennis_club)), params: { team: { name: 'Renamed' } }

    assert_redirected_to team_path(teams(:tennis_club))
    assert_equal 'Renamed', teams(:tennis_club).reload.name
  end

  test '#update, a member who is not the owner is rejected' do
    sign_in users(:boris)
    patch team_path(teams(:tennis_club)), params: { team: { name: 'Renamed' } }

    assert_redirected_to root_path
    assert_equal 'Tennis Club', teams(:tennis_club).reload.name
  end

  test '#update, rejects a blank name' do
    sign_in users(:anna)
    patch team_path(teams(:tennis_club)), params: { team: { name: '' } }

    assert_response :unprocessable_content
    assert_equal 'Tennis Club', teams(:tennis_club).reload.name
  end
end
