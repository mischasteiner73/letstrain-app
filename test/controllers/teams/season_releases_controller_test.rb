# frozen_string_literal: true

require 'test_helper'

module Teams
  class SeasonReleasesControllerTest < ActionDispatch::IntegrationTest
    setup do
      @team = teams(:tennis_club)
      @season = seasons(:winter)
    end

    test '#create and #destroy, an admin releases the plan and locks it again' do
      sign_in users(:carla)
      post team_season_release_path(@team, @season)

      assert_predicate @season.reload, :state_released?

      delete team_season_release_path(@team, @season)

      assert_predicate @season.reload, :state_locked?
    end

    test '#create, a plain member can not release' do
      sign_in users(:boris)
      post team_season_release_path(@team, @season)

      assert_predicate @season.reload, :state_locked?
    end

    test 'a released season can not be generated again' do
      sign_in users(:carla)
      @season.state_released!

      assert_no_difference -> { @season.optimization_runs.count } do
        post team_season_optimization_runs_path(@team, @season)
      end
    end

    test 'a released season can still be evaluated' do
      sign_in users(:carla)
      @season.state_released!

      assert_difference -> { @season.optimization_runs.count }, 1 do
        post team_season_optimization_runs_path(@team, @season, kind: :evaluate)
      end
    end
  end
end
