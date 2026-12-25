# frozen_string_literal: true

module Optimizations
  # Puts the seats of the optimizer result into the season. Pinned seats are never touched.
  class ResultApplier
    def initialize(season, schedule)
      @season = season
      @schedule = schedule
    end

    def apply
      assignments = schedule.fetch('trainingSeats').to_h { |seat| [seat['id'], seat['personId']] }

      TrainingSeat.transaction do
        seats = season.training_seats.where(pinned: false).to_a
        free(seats)
        assign(seats, assignments)
      end
    end

    private

    attr_reader :season, :schedule

    # Freeing first, so a member can change seats within a training without clashing with themselves.
    def free(seats)
      seats.each { |seat| seat.update!(team_member_id: nil) }
    end

    def assign(seats, assignments)
      seats.each { |seat| seat.update!(team_member_id: assignments[seat.id]) if assignments[seat.id] }
    end
  end
end
