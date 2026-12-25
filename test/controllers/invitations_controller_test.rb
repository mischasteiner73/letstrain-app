# frozen_string_literal: true

require 'test_helper'

class InvitationsControllerTest < ActionDispatch::IntegrationTest
  test '#accept, connects the signed in user with the team member' do
    sign_in users(:dora)
    get accept_invitation_path('token-erik')

    assert_redirected_to team_path(teams(:tennis_club))
    assert_equal 'Willkommen im Team Tennis Club!', flash[:notice]
    assert_equal users(:dora), team_members(:erik_invited).reload.user
  end

  test '#accept, an anonymous visitor must sign in first' do
    get accept_invitation_path('token-erik')

    assert_redirected_to new_user_session_path
    assert_nil team_members(:erik_invited).reload.user
  end

  test '#accept, rejects an unknown or used token' do
    sign_in users(:dora)
    get accept_invitation_path('token-anna')

    assert_redirected_to root_path
    assert_nil flash[:notice]
    assert_predicate flash[:alert], :present?
  end

  test '#accept, a user who is already a member of the team is rejected' do
    sign_in users(:anna)
    get accept_invitation_path('token-erik')

    assert_redirected_to root_path
    assert_nil team_members(:erik_invited).reload.user
  end
end
