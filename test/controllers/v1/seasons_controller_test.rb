# frozen_string_literal: true

require 'test_helper'

module V1
  class SeasonsControllerTest < ActionDispatch::IntegrationTest
    setup do
      seasons(:winter).state_released!
    end

    test '#show, a member gets the plan without update rights' do
      sign_in users(:boris)
      get v1_season_path(seasons(:winter))

      assert_response :success
      plan = response.parsed_body

      assert_equal seasons(:winter).id, plan['season']['id']
      assert_equal 2, plan['training_sessions'].size
      assert_equal 12, plan['seats'].size
      assert_equal 4, plan['members'].size
    end

    test '#show, a member gets no plan while the season is locked' do
      seasons(:winter).state_locked!
      sign_in users(:boris)
      get v1_season_path(seasons(:winter))

      assert_response :forbidden

      sign_in users(:carla)
      get v1_season_path(seasons(:winter))

      assert_response :success
    end

    test '#show, only an admin gets update rights' do
      sign_in users(:boris)
      get v1_season_path(seasons(:winter))

      assert_not response.parsed_body['policies']['seats']['update']

      sign_in users(:carla)
      get v1_season_path(seasons(:winter))

      assert response.parsed_body['policies']['seats']['update']
    end

    test '#show, only an admin learns which seats were given by hand' do
      sign_in users(:boris)
      get v1_season_path(seasons(:winter))

      assert(response.parsed_body['seats'].none? { |seat| seat.key?('pinned') })

      sign_in users(:carla)
      get v1_season_path(seasons(:winter))

      seats = response.parsed_body['seats']

      assert(seats.all? { |seat| seat.key?('pinned') })
      assert(seats.any? { |seat| seat['pinned'] })
    end

    test '#show, gives a percentage member the expected range of trainings' do
      sign_in users(:boris)
      get v1_season_path(seasons(:winter))

      anna = response.parsed_body['members'].find { |member| member['id'] == team_members(:anna_in_tennis_club).id }

      assert_equal %w[max min], anna['expected_trainings'].keys.sort
    end

    test '#show, lists the absences of the season on the member' do
      sign_in users(:boris)
      get v1_season_path(seasons(:winter))

      boris = response.parsed_body['members'].find { |member| member['id'] == team_members(:boris_in_tennis_club).id }

      assert_equal [{ 'starts_on' => '2026-12-20', 'ends_on' => '2027-01-03' }], boris['absences']
    end

    test '#show, is not found for outsiders and for seasons of other teams' do
      sign_in users(:dora)
      get v1_season_path(seasons(:winter))

      assert_response :not_found

      sign_in users(:anna)
      get v1_season_path(seasons(:other_season))

      assert_response :not_found
    end
  end
end
