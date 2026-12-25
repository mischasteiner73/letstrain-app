# frozen_string_literal: true

module Teams
  class SeasonsController < ApplicationController
    before_action :set_team
    before_action :set_season, only: %i[show edit update destroy]

    def index
      authorize @team, :show?
      @seasons = @team.seasons.order(starts_on: :desc)
    end

    def show; end

    def new
      @season = @team.seasons.new
      authorize @season
    end

    def edit; end

    def create
      @season = @team.seasons.new(season_params)
      authorize @season

      if @season.save
        SeasonAnnouncementJob.perform_later(@season) if @season.send_absence_reminder_mails?
        redirect_to team_season_path(@team, @season)
      else
        render :new, status: :unprocessable_content
      end
    end

    def update
      if @season.update(season_params)
        redirect_to team_season_path(@team, @season)
      else
        render :edit, status: :unprocessable_content
      end
    end

    def destroy
      @season.destroy!

      redirect_to team_seasons_path(@team)
    end

    private

    def set_team
      @team = policy_scope(Team).find_by!(url_identifier: params.expect(:team_url_identifier))
    end

    def set_season
      @season = @team.seasons.find(params.expect(:id))
      authorize @season
    end

    def season_params
      params.expect(season: %i[name starts_on ends_on absence_deadline send_absence_reminder_mails])
    end
  end
end
