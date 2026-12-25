# frozen_string_literal: true

require 'test_helper'

module Teams
  class SeasonsControllerTest < ActionDispatch::IntegrationTest
    SEASON = { name: 'Sommer 2027', starts_on: '2027-04-01', ends_on: '2027-09-30',
               absence_deadline: '2027-03-15' }.freeze

    setup do
      @team = teams(:tennis_club)
    end

    test '#create, announces the season to every member when reminder mails are switched on' do
      sign_in users(:carla)

      assert_enqueued_with(job: SeasonAnnouncementJob) do
        post team_seasons_path(@team), params: { season: SEASON.merge(send_absence_reminder_mails: '1') }
      end
    end

    test '#create, sends no announcement when reminder mails are switched off' do
      sign_in users(:carla)

      assert_no_enqueued_jobs only: SeasonAnnouncementJob do
        post team_seasons_path(@team), params: { season: SEASON }
      end
      assert_equal 1, @team.seasons.where(name: 'Sommer 2027').count
    end

    test '#index and #show, a plain member sees the seasons' do
      sign_in users(:boris)
      get team_seasons_path(@team)

      assert_response :success

      get team_season_path(@team, seasons(:winter))

      assert_response :success
    end

    test '#index and #show, are not found for outsiders and for seasons of other teams' do
      sign_in users(:dora)
      get team_seasons_path(@team)

      assert_response :not_found

      sign_in users(:anna)
      get team_season_path(@team, seasons(:other_season))

      assert_response :not_found
    end

    test '#new and #edit, render the forms for an admin' do
      sign_in users(:carla)
      get new_team_season_path(@team)

      assert_response :success

      get edit_team_season_path(@team, seasons(:winter))

      assert_response :success
    end

    test '#create, the owner adds a season' do
      sign_in users(:anna)

      assert_difference 'Season.count', 1 do
        post team_seasons_path(@team), params: { season: SEASON }
      end

      assert_redirected_to team_season_path(@team, Season.find_by!(name: 'Sommer 2027'))
    end

    test '#create, renders errors when the end is before the start' do
      sign_in users(:anna)

      assert_no_difference 'Season.count' do
        post team_seasons_path(@team), params: { season: SEASON.merge(ends_on: '2027-03-01') }
      end

      assert_response :unprocessable_content
    end

    test '#create, a plain member is rejected' do
      sign_in users(:boris)

      assert_no_difference 'Season.count' do
        post team_seasons_path(@team), params: { season: SEASON }
      end

      assert_redirected_to root_path
    end

    test '#update, an admin changes a season' do
      sign_in users(:carla)
      patch team_season_path(@team, seasons(:winter)), params: { season: { name: 'Winter neu' } }

      assert_redirected_to team_season_path(@team, seasons(:winter))
      assert_equal 'Winter neu', seasons(:winter).reload.name
    end

    test '#destroy, an admin deletes a season and a plain member cannot' do
      sign_in users(:boris)

      assert_no_difference 'Season.count' do
        delete team_season_path(@team, seasons(:winter))
      end

      sign_in users(:carla)

      assert_difference 'Season.count', -1 do
        delete team_season_path(@team, seasons(:winter))
      end

      assert_redirected_to team_seasons_path(@team)
    end

    test '#update, rejects a blank name' do
      sign_in users(:carla)
      patch team_season_path(@team, seasons(:winter)), params: { season: { name: '' } }

      assert_response :unprocessable_content
      assert_equal 'Winter 2026/27', seasons(:winter).reload.name
    end
  end
end
