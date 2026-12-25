# frozen_string_literal: true

module Teams
  class ChangeRequestsController < ApplicationController
    before_action :set_team
    before_action :set_team_member
    before_action :authorize_member, only: :index
    before_action :set_change_request, only: %i[accept reject withdraw]
    before_action :set_kind, only: %i[new create]

    def index
      @change_requests = ChangeRequest.involving_member(@team_member).newest_first
                                      .includes(:requester, :counterpart, requester_seat: :training_session,
                                                                          requested_seat: :training_session)
    end

    def new
      @change_request = ChangeRequest.new(requester_seat: requester_seat)
      authorize @change_request
      load_candidates
    end

    def create
      @change_request = ChangeRequest.new(change_request_params.merge(requester_seat: requester_seat))
      authorize @change_request

      if @change_request.save
        redirect_to team_team_member_change_requests_path(@team, @team_member), notice: t('.created')
      else
        load_candidates
        render :new, status: :unprocessable_content
      end
    end

    def accept
      authorize @change_request
      @change_request.accept!
      notice = @change_request.state_accepted? ? t('.accepted') : t('.obsolete')
      redirect_to team_team_member_change_requests_path(@team, @team_member), notice:
    end

    def reject
      authorize @change_request
      @change_request.reject!
      redirect_to team_team_member_change_requests_path(@team, @team_member)
    end

    def withdraw
      authorize @change_request
      @change_request.withdraw!
      redirect_to team_team_member_change_requests_path(@team, @team_member)
    end

    private

    def set_team
      @team = policy_scope(Team).find_by!(url_identifier: params.expect(:team_url_identifier))
    end

    def set_team_member
      @team_member = @team.team_members.find(params.expect(:team_member_id))
    end

    def authorize_member
      authorize @team_member, :show_change_requests?
    end

    def set_change_request
      @change_request = ChangeRequest.involving_member(@team_member).find(params.expect(:id))
    end

    def requester_seat
      @team_member.training_seats.find(params.expect(:requester_seat_id))
    end

    def change_request_params
      params.expect(change_request: %i[requested_seat_id counterpart_id])
    end

    def set_kind
      @kind = params.fetch(:kind, nil) == 'handover' ? :handover : :swap
    end

    def load_candidates
      candidates = ChangeRequests::Candidates.new(@change_request.requester_seat)
      @candidates = @kind == :swap ? candidates.seats : candidates.members
    end
  end
end
