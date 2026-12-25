# frozen_string_literal: true

require 'test_helper'

module Teams
  class InvitationsControllerTest < ActionDispatch::IntegrationTest
    test '#create, the owner sends the invitation mail' do
      sign_in users(:anna)

      assert_enqueued_emails 1 do
        post team_team_member_invitation_path(teams(:tennis_club), team_members(:erik_invited))
      end

      assert_redirected_to team_team_members_path(teams(:tennis_club))
    end

    test '#create, a member who is not the owner cannot invite' do
      sign_in users(:boris)

      assert_no_enqueued_emails do
        post team_team_member_invitation_path(teams(:tennis_club), team_members(:erik_invited))
      end

      assert_redirected_to root_path
    end

    test '#create, an already joined member cannot be invited' do
      sign_in users(:anna)

      assert_no_enqueued_emails do
        post team_team_member_invitation_path(teams(:tennis_club), team_members(:boris_in_tennis_club))
      end

      assert_redirected_to root_path
    end
  end
end
