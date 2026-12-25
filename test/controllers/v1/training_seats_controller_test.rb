# frozen_string_literal: true

require 'test_helper'

module V1
  class TrainingSeatsControllerTest < ActionDispatch::IntegrationTest
    setup do
      @free_seat = training_sessions(:winter_second).training_seats.free.first
      @taken_free_seat = training_sessions(:winter_first).training_seats.free.first
      @boris = team_members(:boris_in_tennis_club)
    end

    test '#update, an admin assigns a free seat and frees it again' do
      sign_in users(:carla)
      patch v1_training_seat_path(@free_seat), params: { training_seat: { team_member_id: @boris.id } }, as: :json

      assert_response :success
      assert_equal @boris.id, response.parsed_body['seat']['team_member_id']
      assert_equal @boris, @free_seat.reload.team_member

      patch v1_training_seat_path(@free_seat), params: { training_seat: { team_member_id: nil } }, as: :json

      assert_response :success
      assert_nil @free_seat.reload.team_member_id
    end

    test '#update, an admin can still change a released plan by hand' do
      seasons(:winter).state_released!
      sign_in users(:carla)
      patch v1_training_seat_path(@free_seat), params: { training_seat: { team_member_id: @boris.id } }, as: :json

      assert_response :success
      assert_equal @boris, @free_seat.reload.team_member
    end

    test '#update, a member cannot sit on two seats of the same training' do
      sign_in users(:carla)
      patch v1_training_seat_path(@taken_free_seat),
            params: { training_seat: { team_member_id: team_members(:anna_in_tennis_club).id } }, as: :json

      assert_response :unprocessable_content
      assert_not_empty response.parsed_body['errors']
      assert_nil @taken_free_seat.reload.team_member_id
    end

    test '#update, a member of another team is rejected' do
      sign_in users(:carla)
      patch v1_training_seat_path(@free_seat),
            params: { training_seat: { team_member_id: team_members(:boris_in_other_team).id } }, as: :json

      assert_response :unprocessable_content
      assert_nil @free_seat.reload.team_member_id
    end

    test '#update, a plain member is forbidden' do
      sign_in users(:boris)
      patch v1_training_seat_path(@free_seat), params: { training_seat: { team_member_id: @boris.id } }, as: :json

      assert_response :forbidden
      assert_nil @free_seat.reload.team_member_id
    end

    test '#update, is not found for outsiders' do
      sign_in users(:dora)
      patch v1_training_seat_path(@free_seat), params: { training_seat: { team_member_id: nil } }, as: :json

      assert_response :not_found
    end
  end
end
