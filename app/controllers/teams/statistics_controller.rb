# frozen_string_literal: true

module Teams
  class StatisticsController < ApplicationController
    before_action :set_team
    before_action :set_season

    def show
      @statistics = ::Seasons::MeetingStatistics.new(@season)
      @costs = ::Seasons::CostStatistics.new(@season)
    end

    private

    def set_team
      @team = policy_scope(Team).find_by!(url_identifier: params.expect(:team_url_identifier))
    end

    def set_season
      @season = @team.seasons.find(params.expect(:season_id))
      authorize @season, :show_statistics?
    end
  end
end
