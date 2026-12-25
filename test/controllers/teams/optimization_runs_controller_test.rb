# frozen_string_literal: true

require 'test_helper'

module Teams
  class OptimizationRunsControllerTest < ActionDispatch::IntegrationTest
    include ActiveJob::TestHelper

    test '#create, an admin starts a run and goes back to the plan' do
      sign_in users(:carla)

      assert_difference -> { seasons(:winter).optimization_runs.count }, 1 do
        post team_season_optimization_runs_path(teams(:tennis_club), seasons(:winter))
      end

      assert_redirected_to team_season_plan_path(teams(:tennis_club), seasons(:winter))
      assert_enqueued_jobs 1, only: OptimizationJob
    end

    test '#create, an admin starts a validation of the plan as it is' do
      sign_in users(:carla)

      post team_season_optimization_runs_path(teams(:tennis_club), seasons(:winter), kind: :evaluate)

      assert_predicate seasons(:winter).optimization_runs.last, :kind_evaluate?
    end

    test '#create, an unknown kind makes a normal run' do
      sign_in users(:carla)

      post team_season_optimization_runs_path(teams(:tennis_club), seasons(:winter), kind: :bogus)

      assert_predicate seasons(:winter).optimization_runs.last, :kind_solve?
    end

    test '#create, does not start a second run while one is active' do
      OptimizationRun.create!(season: seasons(:winter))
      sign_in users(:carla)

      assert_no_difference -> { OptimizationRun.count } do
        post team_season_optimization_runs_path(teams(:tennis_club), seasons(:winter))
      end

      assert_redirected_to root_path
    end

    test '#create, a plain member is not allowed' do
      sign_in users(:boris)

      assert_no_difference -> { OptimizationRun.count } do
        post team_season_optimization_runs_path(teams(:tennis_club), seasons(:winter))
      end

      assert_redirected_to root_path
    end

    test '#create, is not found for outsiders' do
      sign_in users(:dora)
      post team_season_optimization_runs_path(teams(:tennis_club), seasons(:winter))

      assert_response :not_found
    end
  end
end
