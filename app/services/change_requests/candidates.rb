# frozen_string_literal: true

module ChangeRequests
  # What the owner of a seat may offer it to. Only candidates without a clash are listed.
  class Candidates
    def initialize(requester_seat)
      @requester_seat = requester_seat
      @requester = requester_seat.team_member
      @season = requester_seat.training_session.season
    end

    def seats
      upcoming_released_seats.where.not(team_member_id: requester.id)
                             .includes(:team_member, :training_session).order('training_sessions.starts_at')
                             .select { |seat| ChangeRequest.new(requester_seat:, requested_seat: seat).valid? }
    end

    def members
      season.team.team_members.where.not(id: requester.id).order(:firstname, :lastname)
            .select { |member| ChangeRequest.new(requester_seat:, counterpart: member).valid? }
    end

    private

    def upcoming_released_seats
      TrainingSeat.assigned.joins(training_session: :season)
                  .where(seasons: { team_id: season.team_id, state: 'released' })
                  .where(training_sessions: { starts_at: Time.current.. })
    end

    attr_reader :requester_seat, :requester, :season
  end
end
