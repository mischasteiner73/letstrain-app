# frozen_string_literal: true

module Teams
  class UpcomingTrainingsController < ApplicationController
    def index
      @team = policy_scope(Team).find_by!(url_identifier: params.expect(:team_url_identifier))
      @team_member = @team.team_members.find(params.expect(:team_member_id))
      authorize @team_member, :show?
      @training_sessions = policy_scope(@team_member.upcoming_training_sessions(nil)).includes(:season)
      @seats = @team_member.training_seats.where(training_session: @training_sessions.map(&:id))
                           .index_by(&:training_session_id)
    end
  end
end
