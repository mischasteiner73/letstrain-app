# frozen_string_literal: true

class HomeController < ApplicationController
  skip_before_action :authenticate_user!, only: :index

  def index
    return render :landing unless current_user

    teams = policy_scope(Team).order(:name).to_a

    if teams.one?
      redirect_to team_path(teams.first)
    elsif teams.empty?
      redirect_to new_team_path
    else
      redirect_to teams_path
    end
  end
end
