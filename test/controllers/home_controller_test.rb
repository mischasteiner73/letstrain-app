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

  test '#index, shows the landing page to a visitor who is not logged in' do
    get root_path

    assert_response :success
    assert_select 'h1', 'Vollautomatische Trainingsplanung'
    assert_select 'a.qa-landing-register[href=?]', new_user_registration_path
    assert_select 'a.qa-landing-login[href=?]', new_user_session_path
  end

  test 'the legal pages are public' do
    get imprint_path

    assert_response :success
    assert_select '.qa-legal-section', text: /Mischa Steiner/

    get privacy_path

    assert_response :success
    assert_select '.qa-legal-section h2', text: 'Weitergabe an Dritte'
  end
end
