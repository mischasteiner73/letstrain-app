# frozen_string_literal: true

require 'test_helper'

module ChangeRequests
  class ClashesTest < ActiveSupport::TestCase
    setup do
      travel_to Time.zone.local(2026, 10, 1, 12)
      seasons(:winter).state_released!
      @boris = team_members(:boris_in_tennis_club)
      @carla = team_members(:carla_in_tennis_club)
      @seat = training_seats(:winter_first_boris)
      @carla_seat = training_seats(:winter_second_free_a)
      @carla_seat.update!(team_member: @carla)
    end

    def reasons(**attributes)
      change_request = ChangeRequest.new(requester_seat: @seat, **attributes)
      change_request.valid?
      Clashes.new(change_request).reasons
    end

    test 'a possible handover and a possible swap have no reasons' do
      assert_empty reasons(counterpart: @carla)
      assert_empty reasons(requested_seat: @carla_seat, counterpart: @carla)
    end

    test 'a started training is a reason' do
      travel_to Time.zone.local(2026, 10, 6, 20)

      assert_includes reasons(counterpart: @carla), :started
    end

    test 'giving the seat to oneself is a reason' do
      assert_includes reasons(counterpart: @boris), :same_member
    end

    test 'swapping within one training is a reason' do
      other = training_seats(:winter_first_anna)

      assert_includes reasons(requested_seat: other, counterpart: team_members(:anna_in_tennis_club)), :same_training
    end

    test 'a member of another team is a reason for a handover' do
      assert_includes reasons(counterpart: team_members(:boris_in_other_team)), :other_team
    end

    test 'a seat of another team is a reason for a swap' do
      other_session = TrainingSession.create!(season: seasons(:other_season), starts_at: '2026-10-20 16:00',
                                              ends_at: '2026-10-20 17:30', participants: 6)
      other_seat = other_session.training_seats.first
      other_seat.update!(team_member: team_members(:boris_in_other_team))

      assert_includes reasons(requested_seat: other_seat, counterpart: team_members(:boris_in_other_team)),
                      :other_team
    end
  end
end
