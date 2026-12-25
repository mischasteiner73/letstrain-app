# frozen_string_literal: true

require 'test_helper'

module Teams
  class TeamMembersControllerTest < ActionDispatch::IntegrationTest
    FRED = { firstname: 'Fred', lastname: 'Ott', email: 'fred@example.com' }.freeze

    setup do
      @team = teams(:tennis_club)
    end

    test '#index, a member sees all members of the team' do
      sign_in users(:boris)
      get team_team_members_path(@team)

      assert_response :success
    end

    test '#index, is not found for outsiders' do
      sign_in users(:dora)
      get team_team_members_path(@team)

      assert_response :not_found
    end

    test '#show, a member sees another member' do
      sign_in users(:boris)
      get team_team_member_path(@team, team_members(:erik_invited))

      assert_response :success
    end

    test '#show, is not found for outsiders and for members of other teams' do
      sign_in users(:dora)
      get team_team_member_path(@team, team_members(:erik_invited))

      assert_response :not_found

      sign_in users(:anna)
      get team_team_member_path(@team, team_members(:boris_in_other_team))

      assert_response :not_found
    end

    test '#new and #edit, render the forms for the owner' do
      sign_in users(:anna)
      get new_team_team_member_path(@team)

      assert_response :success

      get edit_team_team_member_path(@team, team_members(:erik_invited))

      assert_response :success
    end

    test '#create, the owner adds a member' do
      sign_in users(:anna)

      assert_difference 'TeamMember.count', 1 do
        post team_team_members_path(@team), params: { team_member: FRED }
      end

      assert_redirected_to team_team_members_path(@team)
    end

    test '#create, renders errors for an invalid email' do
      sign_in users(:anna)

      assert_no_difference 'TeamMember.count' do
        post team_team_members_path(@team), params: { team_member: FRED.merge(email: 'nope') }
      end

      assert_response :unprocessable_content
    end

    test '#create, a member who is not the owner is rejected' do
      sign_in users(:boris)

      assert_no_difference 'TeamMember.count' do
        post team_team_members_path(@team), params: { team_member: FRED }
      end

      assert_redirected_to root_path
    end

    test '#update, an admin sets a minimum and maximum of trainings' do
      sign_in users(:carla)
      patch team_team_member_path(@team, team_members(:erik_invited)),
            params: { team_member: { play_mode: 'range', minimum_trainings: 2, maximum_trainings: 3 } }
      member = team_members(:erik_invited).reload

      assert_predicate member, :play_mode_range?
      assert_equal [2, 3], [member.minimum_trainings, member.maximum_trainings]
    end

    test '#update, an admin sets the play percentage' do
      sign_in users(:carla)
      patch team_team_member_path(@team, team_members(:erik_invited)), params: { team_member: { play_percentage: 60 } }

      assert_equal 60, team_members(:erik_invited).reload.play_percentage
    end

    test '#update, the owner changes a member' do
      sign_in users(:anna)
      patch team_team_member_path(@team, team_members(:erik_invited)), params: { team_member: { firstname: 'Erich' } }

      assert_redirected_to team_team_member_path(@team, team_members(:erik_invited))
      assert_equal 'Erich', team_members(:erik_invited).reload.firstname
    end

    test '#destroy, the owner deletes a member' do
      sign_in users(:anna)

      assert_difference 'TeamMember.count', -1 do
        delete team_team_member_path(@team, team_members(:erik_invited))
      end
    end

    test '#destroy, the owner member cannot be deleted' do
      sign_in users(:anna)

      assert_no_difference 'TeamMember.count' do
        delete team_team_member_path(@team, team_members(:anna_in_tennis_club))
      end

      assert_redirected_to root_path
    end

    test '#destroy, a member of another team cannot be reached' do
      sign_in users(:anna)
      delete team_team_member_path(@team, team_members(:boris_in_other_team))

      assert_response :not_found
    end
  end
end
