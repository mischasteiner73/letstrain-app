# frozen_string_literal: true

module ChangeRequests
  # Everything that would make a request impossible: finished trainings, locked seasons, doubled members.
  class Clashes
    def initialize(change_request)
      @change_request = change_request
    end

    def reasons
      keys = []
      keys << :not_released unless seasons.all?(&:state_released?)
      keys << :already_requested if other_open_request?
      keys << :started if sessions.any? { |session| session.starts_at <= Time.current }
      keys + (change_request.swap? ? swap_keys : handover_keys)
    end

    private

    attr_reader :change_request

    delegate :requester, :counterpart, :requester_seat, :requested_seat, to: :change_request

    def season
      requester_seat.training_session.season
    end

    def seasons
      sessions.map(&:season).uniq
    end

    def teams_differ?
      seasons.map(&:team_id).uniq.many?
    end

    def sessions
      [requester_seat, requested_seat].compact.map(&:training_session)
    end

    def other_open_request?
      seats = [requester_seat, requested_seat].compact
      open = ChangeRequest.state_created.where.not(id: change_request.id)
      open.where(requester_seat: seats).or(open.where(requested_seat: seats)).exists?
    end

    def swap_keys
      keys = swap_member_keys
      keys << :same_training if sessions.uniq.one?
      keys << :same_member if counterpart == requester
      keys << :other_team if teams_differ?
      keys
    end

    def swap_member_keys
      member_keys(requester, requested_seat.training_session) +
        member_keys(counterpart, requester_seat.training_session)
    end

    def handover_keys
      keys = member_keys(counterpart, requester_seat.training_session)
      keys << :same_member if counterpart == requester
      keys << :other_team if counterpart.team_id != season.team_id
      keys
    end

    def member_keys(member, session)
      session.training_seats.exists?(team_member: member) ? [:already_in_training] : []
    end
  end
end
