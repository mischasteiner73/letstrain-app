# frozen_string_literal: true

class InvitationsController < ApplicationController
  def accept
    team_member = TeamMember.find_by(token: params[:id], user: nil)

    if team_member.nil?
      redirect_to root_path, alert: t('.invalid')
    elsif team_member.team.member?(current_user)
      redirect_to root_path, alert: t('.already_member')
    else
      join(team_member)
    end
  end

  private

  def join(team_member)
    team_member.accept_invitation!(current_user)
    redirect_to team_path(team_member.team), notice: t('.success', team: team_member.team.name)
  end
end
