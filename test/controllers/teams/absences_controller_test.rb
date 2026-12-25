# frozen_string_literal: true

require 'test_helper'

module Teams
  class AbsencesControllerTest < ActionDispatch::IntegrationTest
    ABSENCE = { starts_on: '2028-02-01', ends_on: '2028-02-14' }.freeze
    LOCKED_ABSENCE = { starts_on: '2027-02-01', ends_on: '2027-02-14' }.freeze

    setup do
      @team = teams(:tennis_club)
      @boris = team_members(:boris_in_tennis_club)
    end

    test '#index, every member sees the absences of a member' do
      sign_in users(:carla)
      get team_team_member_absences_path(@team, @boris)

      assert_response :success
    end

    test '#index, is not found for outsiders' do
      sign_in users(:dora)
      get team_team_member_absences_path(@team, @boris)

      assert_response :not_found
    end

    test '#create, a member adds an absence for themselves' do
      sign_in users(:boris)

      assert_difference 'Absence.count', 1 do
        post team_team_member_absences_path(@team, @boris), params: { absence: ABSENCE }
      end
      assert_redirected_to team_team_member_absences_path(@team, @boris)
    end

    test '#create, a plain member cannot add an absence for someone else' do
      sign_in users(:boris)

      assert_no_difference 'Absence.count' do
        post team_team_member_absences_path(@team, team_members(:anna_in_tennis_club)), params: { absence: ABSENCE }
      end
      assert_redirected_to root_path
    end

    test '#create, an admin adds an absence for any member' do
      sign_in users(:carla)

      assert_difference 'Absence.count', 1 do
        post team_team_member_absences_path(@team, @boris), params: { absence: ABSENCE }
      end
    end

    test '#create, an invalid absence creates nothing' do
      sign_in users(:boris)

      assert_no_difference 'Absence.count' do
        post team_team_member_absences_path(@team, @boris), params: { absence: ABSENCE.merge(ends_on: '2027-01-01') }
      end
      assert_response :unprocessable_content
    end

    test '#update and #destroy, a member changes and deletes their own absence' do
      sign_in users(:boris)
      patch team_team_member_absence_path(@team, @boris, absences(:boris_summer)), params: { absence: ABSENCE }

      assert_equal Date.new(2028, 2, 1), absences(:boris_summer).reload.starts_on

      assert_difference 'Absence.count', -1 do
        delete team_team_member_absence_path(@team, @boris, absences(:boris_summer))
      end
    end

    test '#create, a member cannot add an absence in a season whose deadline has passed, an admin can' do
      sign_in users(:boris)

      assert_no_difference 'Absence.count' do
        post team_team_member_absences_path(@team, @boris), params: { absence: LOCKED_ABSENCE }
      end
      assert_response :unprocessable_content

      sign_in users(:carla)

      assert_difference 'Absence.count', 1 do
        post team_team_member_absences_path(@team, @boris), params: { absence: LOCKED_ABSENCE }
      end
    end

    test '#update and #destroy, a member cannot change or delete an absence in a locked season' do
      sign_in users(:boris)
      patch team_team_member_absence_path(@team, @boris, absences(:boris_holiday)), params: { absence: ABSENCE }

      assert_equal Date.new(2026, 12, 20), absences(:boris_holiday).reload.starts_on

      assert_no_difference 'Absence.count' do
        delete team_team_member_absence_path(@team, @boris, absences(:boris_holiday))
      end
    end

    test '#update, a member cannot move an absence into a locked season' do
      sign_in users(:boris)
      patch team_team_member_absence_path(@team, @boris, absences(:boris_summer)), params: { absence: LOCKED_ABSENCE }

      assert_equal Date.new(2028, 7, 1), absences(:boris_summer).reload.starts_on
    end

    test '#create, a member can add an absence while the deadline of the season is still open' do
      seasons(:winter).update!(absence_deadline: Date.current)
      sign_in users(:boris)

      assert_difference 'Absence.count', 1 do
        post team_team_member_absences_path(@team, @boris), params: { absence: LOCKED_ABSENCE }
      end
    end

    test '#update and #destroy, a plain member cannot touch the absence of another member' do
      sign_in users(:boris)
      anna = team_members(:anna_in_tennis_club)
      patch team_team_member_absence_path(@team, anna, absences(:anna_trip)),
            params: { absence: ABSENCE.merge(ends_on: '2028-03-01') }

      assert_equal Date.new(2027, 2, 7), absences(:anna_trip).reload.ends_on

      assert_no_difference 'Absence.count' do
        delete team_team_member_absence_path(@team, anna, absences(:anna_trip))
      end
    end

    test '#new, a member sees the form for themselves and not for someone else' do
      sign_in users(:boris)
      get new_team_team_member_absence_path(@team, @boris)

      assert_response :success

      get new_team_team_member_absence_path(@team, team_members(:carla_in_tennis_club))

      assert_redirected_to root_path
    end

    test '#update, rejects an absence without dates' do
      sign_in users(:boris)
      patch team_team_member_absence_path(@team, @boris, absences(:boris_summer)),
            params: { absence: { starts_on: '' } }

      assert_response :unprocessable_content
      assert_not_nil absences(:boris_summer).reload.starts_on
    end
  end
end
