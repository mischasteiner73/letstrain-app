# frozen_string_literal: true

require 'test_helper'

module Teams
  class ChangeRequestsControllerTest < ActionDispatch::IntegrationTest
    setup do
      travel_to Time.zone.local(2026, 10, 1, 12)
      seasons(:winter).state_released!
      @team = teams(:tennis_club)
      @boris = team_members(:boris_in_tennis_club)
      @carla = team_members(:carla_in_tennis_club)
      @seat = training_seats(:winter_first_boris)
    end

    test '#index, a member sees their own requests, a plain member not those of others' do
      sign_in users(:boris)
      get team_team_member_change_requests_path(@team, @boris)

      assert_response :success

      get team_team_member_change_requests_path(@team, @carla)

      assert_redirected_to root_path
    end

    test '#new, offers the candidates for a swap and a handover' do
      sign_in users(:boris)
      get new_team_team_member_change_request_path(@team, @boris, requester_seat_id: @seat.id, kind: :handover)

      assert_response :success

      get new_team_team_member_change_request_path(@team, @boris, requester_seat_id: @seat.id, kind: :swap)

      assert_response :success
    end

    test '#new, is refused for the seat of somebody else' do
      sign_in users(:boris)
      get new_team_team_member_change_request_path(@team, @boris,
                                                   requester_seat_id: training_seats(:winter_first_anna).id)

      assert_response :not_found
    end

    test '#create, a member hands a seat over' do
      sign_in users(:boris)

      assert_difference 'ChangeRequest.count', 1 do
        post team_team_member_change_requests_path(@team, @boris),
             params: { requester_seat_id: @seat.id, change_request: { counterpart_id: @carla.id } }
      end
      assert_redirected_to team_team_member_change_requests_path(@team, @boris)
    end

    test '#create, a request with a clash creates nothing' do
      sign_in users(:boris)

      assert_no_difference 'ChangeRequest.count' do
        post team_team_member_change_requests_path(@team, @boris),
             params: { requester_seat_id: @seat.id, kind: :handover,
                       change_request: { counterpart_id: team_members(:anna_in_tennis_club).id } }
      end
      assert_response :unprocessable_content
    end

    test '#accept, only the counterpart answers and the seat moves' do
      request = ChangeRequest.create!(requester_seat: @seat, counterpart: @carla)
      sign_in users(:boris)
      patch accept_team_team_member_change_request_path(@team, @boris, request)

      assert_redirected_to root_path
      assert_equal @boris, @seat.reload.team_member

      sign_in users(:carla)
      patch accept_team_team_member_change_request_path(@team, @carla, request)

      assert_equal @carla, @seat.reload.team_member
    end

    test '#reject keeps the request, #withdraw deletes it' do
      sign_in users(:carla)
      rejected = ChangeRequest.create!(requester_seat: @seat, counterpart: @carla)
      patch reject_team_team_member_change_request_path(@team, @carla, rejected)

      assert_predicate rejected.reload, :state_rejected?

      withdrawn = ChangeRequest.create!(requester_seat: @seat, counterpart: @carla)
      sign_in users(:boris)
      patch withdraw_team_team_member_change_request_path(@team, @boris, withdrawn)

      assert_not ChangeRequest.exists?(withdrawn.id)
    end
  end
end
