# frozen_string_literal: true

module Teams
  class PlansController < ApplicationController
    before_action :set_team
    before_action :set_season

    def show
      run_policy = policy(OptimizationRun.new(season: @season))
      @latest_run = @season.optimization_runs.latest_first.first if run_policy.show?
      @can_generate = run_policy.generation_possible?
      @can_evaluate = run_policy.evaluation_possible?
    end

    private

    def set_team
      @team = policy_scope(Team).find_by!(url_identifier: params.expect(:team_url_identifier))
    end

    def set_season
      @season = @team.seasons.find(params.expect(:season_id))
      authorize @season, :show_plan?
    end
  end
end
