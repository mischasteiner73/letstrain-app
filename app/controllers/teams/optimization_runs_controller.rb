# frozen_string_literal: true

module Teams
  class OptimizationRunsController < ApplicationController
    before_action :set_team
    before_action :set_season

    def create
      run = @season.optimization_runs.new(kind:)
      authorize run, run.kind_solve? ? :generation_possible? : :evaluation_possible?

      if run.save
        redirect_to team_season_plan_path(@team, @season), notice: t('.started')
      else
        redirect_to team_season_plan_path(@team, @season), alert: run.errors.full_messages.to_sentence
      end
    end

    private

    def kind
      params.fetch(:kind, nil).presence_in(OptimizationRun.kinds.keys) || :solve
    end

    def set_team
      @team = policy_scope(Team).find_by!(url_identifier: params.expect(:team_url_identifier))
    end

    def set_season
      @season = @team.seasons.find(params.expect(:season_id))
    end
  end
end
