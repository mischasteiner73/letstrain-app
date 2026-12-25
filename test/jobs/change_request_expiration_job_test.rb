# frozen_string_literal: true

require 'test_helper'

class ChangeRequestExpirationJobTest < ActiveJob::TestCase
  test 'expires open requests of trainings that have started and keeps the others' do
    travel_to Time.zone.local(2026, 10, 1, 12)
    seasons(:winter).state_released!
    carla = team_members(:carla_in_tennis_club)
    started = ChangeRequest.create!(requester_seat: training_seats(:winter_first_boris), counterpart: carla)
    coming = ChangeRequest.create!(requester_seat: training_seats(:winter_first_anna), counterpart: carla)
    training_sessions(:winter_first).update_columns(starts_at: Time.zone.local(2026, 9, 30, 18)) # rubocop:disable Rails/SkipsModelValidations
    coming.requester_seat.update_columns(training_session_id: training_sessions(:winter_second).id) # rubocop:disable Rails/SkipsModelValidations

    ChangeRequestExpirationJob.perform_now

    assert_predicate started.reload, :state_expired?
    assert_predicate coming.reload, :state_created?
  end
end
