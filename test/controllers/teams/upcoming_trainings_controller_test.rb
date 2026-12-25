# frozen_string_literal: true

require 'test_helper'

module Teams
  class UpcomingTrainingsControllerTest < ActionDispatch::IntegrationTest
    setup do
      @team = teams(:tennis_club)
      @boris = team_members(:boris_in_tennis_club)
    end

    test '#index, every member sees the upcoming trainings of a member' do
      sign_in users(:carla)
      get team_team_member_upcoming_trainings_path(@team, @boris)

      assert_response :success
    end

    test '#index, is not found for outsiders' do
      sign_in users(:dora)
      get team_team_member_upcoming_trainings_path(@team, @boris)

      assert_response :not_found
    end
  end
end
