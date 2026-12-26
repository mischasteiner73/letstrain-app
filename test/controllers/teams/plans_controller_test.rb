# frozen_string_literal: true

require 'test_helper'

module Teams
  class PlansControllerTest < ActionDispatch::IntegrationTest
    test '#show, a member sees the plan page once the season is released' do
      seasons(:winter).state_released!
      sign_in users(:boris)
      get team_season_plan_path(teams(:tennis_club), seasons(:winter))

      assert_response :success
    end

    test '#show, a member is turned away while the season is locked, an admin is not' do
      sign_in users(:boris)
      get team_season_plan_path(teams(:tennis_club), seasons(:winter))

      assert_redirected_to root_path

      sign_in users(:carla)
      get team_season_plan_path(teams(:tennis_club), seasons(:winter))

      assert_response :success
    end

    test '#show, only an admin gets the optimization panel and its button' do
      seasons(:winter).optimization_runs.create!(state: :finished, feasible: true, finished_at: Time.current)
      seasons(:winter).state_released!
      sign_in users(:boris)
      get team_season_plan_path(teams(:tennis_club), seasons(:winter))

      assert_response :success
      assert_select '.qa-optimization-run', count: 0
      assert_select '.qa-toggle-drawer', count: 0

      sign_in users(:carla)
      get team_season_plan_path(teams(:tennis_club), seasons(:winter))

      assert_select '.qa-optimization-run', count: 1
      assert_select '.qa-toggle-drawer', minimum: 1
    end

    test '#show, is not found for outsiders' do
      sign_in users(:dora)
      get team_season_plan_path(teams(:tennis_club), seasons(:winter))

      assert_response :not_found
    end
  end
end
