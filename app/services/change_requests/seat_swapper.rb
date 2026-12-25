# frozen_string_literal: true

module ChangeRequests
  # Moves the seats of an accepted request. The seats are pinned, so the optimizer keeps them.
  class SeatSwapper
    def initialize(change_request)
      @change_request = change_request
    end

    def run
      change_request.requester_seat.assign_manually(change_request.counterpart_id)
      change_request.requested_seat&.assign_manually(change_request.requester_id)
    end

    private

    attr_reader :change_request
  end
end
