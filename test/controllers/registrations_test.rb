# frozen_string_literal: true

require 'test_helper'

class RegistrationsTest < ActionDispatch::IntegrationTest
  PARAMS = {
    firstname: 'Erik', lastname: 'Huber', email: 'erik@example.com', password: 'password123',
    password_confirmation: 'password123'
  }.freeze

  test 'signing up with an invitation token joins the team' do
    assert_difference 'User.count', 1 do
      post user_registration_path, params: { invitation_token: 'token-erik', user: PARAMS }
    end

    assert_redirected_to team_path(teams(:tennis_club))
    assert_equal 'erik@example.com', team_members(:erik_invited).reload.user.email
  end

  test 'signing up without a token does not touch any team member' do
    post user_registration_path, params: { user: PARAMS }

    assert_nil team_members(:erik_invited).reload.user
  end
end
