# frozen_string_literal: true

require 'test_helper'

module Teams
  class TeamMemberRolesTest < ActionDispatch::IntegrationTest
    FRED = { firstname: 'Fred', lastname: 'Ott', email: 'fred@example.com' }.freeze

    setup do
      @team = teams(:tennis_club)
    end

    test '#update, the owner makes a member an admin' do
      sign_in users(:anna)
      patch team_team_member_path(@team, team_members(:erik_invited)), params: { team_member: { role: 'admin' } }

      assert_predicate team_members(:erik_invited).reload, :role_admin?
    end

    test '#update, the role of the owner cannot be changed' do
      sign_in users(:anna)
      patch team_team_member_path(@team, team_members(:anna_in_tennis_club)), params: { team_member: { role: 'user' } }

      assert_predicate team_members(:anna_in_tennis_club).reload, :role_admin?
    end

    test '#update, an admin can change roles of members' do
      sign_in users(:carla)
      patch team_team_member_path(@team, team_members(:erik_invited)),
            params: { team_member: { firstname: 'Erich', role: 'admin' } }

      assert_equal 'Erich', team_members(:erik_invited).reload.firstname
      assert_predicate team_members(:erik_invited), :role_admin?
    end

    test '#update, an admin cannot change the role of the owner' do
      sign_in users(:carla)
      patch team_team_member_path(@team, team_members(:anna_in_tennis_club)), params: { team_member: { role: 'user' } }

      assert_predicate team_members(:anna_in_tennis_club).reload, :role_admin?
    end

    test '#create, an admin can add a member as admin' do
      sign_in users(:carla)
      post team_team_members_path(@team), params: { team_member: FRED.merge(role: 'admin') }

      assert_predicate TeamMember.find_by!(email: FRED[:email]), :role_admin?
    end
  end
end
