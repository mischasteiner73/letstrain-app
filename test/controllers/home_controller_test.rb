# frozen_string_literal: true

require 'test_helper'

class HomeControllerTest < ActionDispatch::IntegrationTest
  test '#index, sends a user without a team to the new team form' do
    sign_in users(:dora)
    get root_path

    assert_redirected_to new_team_path
  end

  test '#index, sends a user with one team to that team' do
    sign_in users(:anna)
    get root_path

    assert_redirected_to team_path(teams(:tennis_club))
  end

  test '#index, sends a user with several teams to the team list' do
    sign_in users(:boris)
    get root_path

    assert_redirected_to teams_path
  end
end
