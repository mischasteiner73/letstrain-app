# frozen_string_literal: true

module V1
  class TrainingSeatsController < BaseController
    def update
      seat = visible_seats.find(params.expect(:id))
      authorize seat

      if seat.assign_manually(params.expect(training_seat: %i[team_member_id])[:team_member_id])
        render json: { seat: V1::Seasons::PlanSerializer.seat(seat) }
      else
        render json: { errors: seat.errors.full_messages }, status: :unprocessable_content
      end
    end

    private

    def visible_seats
      TrainingSeat.joins(training_session: :season).where(seasons: { team_id: visible_team_ids })
    end
  end
end
