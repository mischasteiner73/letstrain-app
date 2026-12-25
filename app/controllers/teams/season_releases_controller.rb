# frozen_string_literal: true

module Teams
  # Releases the plan of a season, or locks it again.
  class SeasonReleasesController < ApplicationController
    before_action :set_team
    before_action :set_season

    def create
      authorize @season, :release?
      @season.state_released!

      redirect_to team_season_path(@team, @season)
    end

    def destroy
      authorize @season, :lock?
      @season.state_locked!

      redirect_to team_season_path(@team, @season)
    end

    private

    def set_team
      @team = policy_scope(Team).find_by!(url_identifier: params.expect(:team_url_identifier))
    end

    def set_season
      @season = @team.seasons.find(params.expect(:season_id))
    end
  end
end
