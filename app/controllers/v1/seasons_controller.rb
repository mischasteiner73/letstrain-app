# frozen_string_literal: true

module V1
  class SeasonsController < BaseController
    def show
      season = Season.where(team_id: visible_team_ids).find(params.expect(:id))
      authorize season, :show_plan?

      render json: V1::Seasons::PlanSerializer.new(season, current_user).serialize
    end
  end
end
