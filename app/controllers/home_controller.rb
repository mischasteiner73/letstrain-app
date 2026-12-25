# frozen_string_literal: true

class HomeController < ApplicationController
  def index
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
