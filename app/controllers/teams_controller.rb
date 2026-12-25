# frozen_string_literal: true

class TeamsController < ApplicationController
  before_action :set_team, only: %i[show edit update]

  def index
    @teams = policy_scope(Team).order(:name)

    redirect_to new_team_path if @teams.empty?
  end

  def show
    @my_team_member = @team.team_members.find_by(user: current_user)
    @season = @team.current_or_upcoming_season
    @upcoming_training_sessions = policy_scope(@my_team_member&.upcoming_training_sessions || TrainingSession.none)
  end

  def new
    @team = Team.new
    authorize @team
  end

  def edit; end

  def create
    @team = Team.new(team_params.merge(user: current_user))
    authorize @team

    if @team.save
      redirect_to team_path(@team)
    else
      render :new, status: :unprocessable_content
    end
  end

  def update
    if @team.update(team_params)
      redirect_to team_path(@team)
    else
      render :edit, status: :unprocessable_content
    end
  end

  private

  def set_team
    @team = policy_scope(Team).find_by!(url_identifier: params.expect(:url_identifier))
    authorize @team
  end

  def team_params
    params.expect(team: [:name])
  end
end
