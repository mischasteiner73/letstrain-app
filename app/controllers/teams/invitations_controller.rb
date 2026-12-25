# frozen_string_literal: true

module Teams
  class InvitationsController < ApplicationController
    def create
      team = policy_scope(Team).find_by!(url_identifier: params.expect(:team_url_identifier))
      team_member = team.team_members.find(params.expect(:team_member_id))
      authorize team_member, :invite?

      InvitationMailer.invite(team_member).deliver_later

      redirect_to team_team_members_path(team), notice: t('.success', email: team_member.email)
    end
  end
end
