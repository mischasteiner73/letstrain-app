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

    test '#show, is not found for outsiders' do
      sign_in users(:dora)
      get team_season_plan_path(teams(:tennis_club), seasons(:winter))

      assert_response :not_found
    end
  end
end
