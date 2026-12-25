# frozen_string_literal: true

require 'test_helper'

module ChangeRequests
  class CandidatesTest < ActiveSupport::TestCase
    setup do
      travel_to Time.zone.local(2026, 10, 1, 12)
      seasons(:winter).state_released!
      @seat = training_seats(:winter_first_boris)
    end

    test '#members leaves out the requester, members already playing' do
      carla = team_members(:carla_in_tennis_club)
      erik = team_members(:erik_invited)
      training_seats(:winter_first_free_a).update!(team_member: erik)

      assert_equal [carla], Candidates.new(@seat).members
    end

    test '#seats lists the future seats of others in other trainings' do
      carla_seat = training_seats(:winter_second_free_a)
      carla_seat.update!(team_member: team_members(:carla_in_tennis_club))

      assert_equal [carla_seat], Candidates.new(@seat).seats
    end

    test '#seats includes released seasons of the same team and skips locked ones' do
      carla = team_members(:carla_in_tennis_club)
      released = seat_in_new_season('Sommer', :released, carla, '2027-04-01')
      seat_in_new_season('Herbst', :locked, carla, '2027-10-01')

      assert_equal [released], Candidates.new(@seat).seats
    end

    private

    def seat_in_new_season(name, state, member, day)
      season = seasons(:winter).team.seasons.create!(name:, state:, starts_on: day, ends_on: day.to_date + 30,
                                                     absence_deadline: '2026-09-15')
      session = season.training_sessions.create!(starts_at: "#{day} 16:00", ends_at: "#{day} 17:30", participants: 6)
      session.training_seats.first.tap { |seat| seat.update!(team_member: member) }
    end
  end
end
