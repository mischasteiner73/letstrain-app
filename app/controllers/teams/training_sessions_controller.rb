# frozen_string_literal: true

module Teams
  class TrainingSessionsController < ApplicationController
    before_action :set_team
    before_action :set_season
    before_action :set_training_session, only: %i[edit update destroy]

    def index
      authorize @season.training_sessions.new
      @training_sessions = @season.training_sessions.chronological
    end

    def new
      @training_session = @season.training_sessions.new
      authorize @training_session
    end

    def edit; end

    def create
      @training_session = @season.training_sessions.new(training_session_params)
      authorize @training_session

      if @training_session.valid?
        TrainingSession.transaction { ::TrainingSessions::Series.new(@training_session).sessions.each(&:save!) }
        redirect_to team_season_training_sessions_path(@team, @season)
      else
        render :new, status: :unprocessable_content
      end
    end

    def update
      if @training_session.update(training_session_params)
        redirect_to team_season_training_sessions_path(@team, @season)
      else
        render :edit, status: :unprocessable_content
      end
    end

    def destroy
      @training_session.destroy!

      redirect_to team_season_training_sessions_path(@team, @season)
    end

    private

    def set_team
      @team = policy_scope(Team).find_by!(url_identifier: params.expect(:team_url_identifier))
    end

    def set_season
      @season = @team.seasons.find(params.expect(:season_id))
    end

    def set_training_session
      @training_session = @season.training_sessions.find(params.expect(:id))
      authorize @training_session
    end

    def training_session_params
      params.expect(training_session: %i[starts_at ends_at participants price repeat])
    end
  end
end
