# frozen_string_literal: true

require 'test_helper'

module Teams
  class TrainingSessionsControllerTest < ActionDispatch::IntegrationTest
    setup do
      @team = teams(:tennis_club)
      @season = seasons(:winter)
    end

    test '#index, a plain member cannot see or create sessions' do
      sign_in users(:boris)
      get team_season_training_sessions_path(@team, @season)

      assert_redirected_to root_path

      assert_no_difference 'TrainingSession.count' do
        post team_season_training_sessions_path(@team, @season),
             params: { training_session: { starts_at: '2026-11-03T18:00', ends_at: '2026-11-03T19:30',
                                           participants: 6 } }
      end
      assert_redirected_to root_path
    end

    test '#index, is not found for outsiders' do
      sign_in users(:dora)
      get team_season_training_sessions_path(@team, @season)

      assert_response :not_found
    end

    test '#create, an admin creates a single session' do
      sign_in users(:carla)

      assert_difference 'TrainingSession.count', 1 do
        post team_season_training_sessions_path(@team, @season),
             params: { training_session: { starts_at: '2026-11-03T18:00', ends_at: '2026-11-03T19:30',
                                           participants: 6 } }
      end
      assert_redirected_to team_season_training_sessions_path(@team, @season)
    end

    test '#create, a weekly repeat creates a session each week until the end of the season' do
      sign_in users(:carla)

      assert_difference 'TrainingSession.count', 26 do
        post team_season_training_sessions_path(@team, @season),
             params: { training_session: { starts_at: '2026-10-06T18:00', ends_at: '2026-10-06T19:30',
                                           participants: 6, repeat: 'weekly' } }
      end
      assert_equal Date.new(2027, 3, 30), @season.training_sessions.maximum(:starts_at).to_date
      assert_equal [6], @season.training_sessions.pluck(:participants).uniq
    end

    test '#create, a weekly repeat copies the price to every session' do
      sign_in users(:carla)

      post team_season_training_sessions_path(@team, @season),
           params: { training_session: { starts_at: '2026-10-06T18:00', ends_at: '2026-10-06T19:30',
                                         participants: 6, price: '12.50', repeat: 'weekly' } }

      assert_equal 26, @season.training_sessions.where(price: 12.5).count
    end

    test '#create, an invalid session creates nothing' do
      sign_in users(:carla)

      assert_no_difference 'TrainingSession.count' do
        post team_season_training_sessions_path(@team, @season),
             params: { training_session: { starts_at: '2026-11-03T18:00', ends_at: '2026-11-03T17:00',
                                           participants: 6, repeat: 'weekly' } }
      end
      assert_response :unprocessable_content
    end

    test '#update, an admin changes a session and the repeat is ignored' do
      sign_in users(:carla)
      session = training_sessions(:winter_first)

      assert_no_difference 'TrainingSession.count' do
        patch team_season_training_session_path(@team, @season, session),
              params: { training_session: { starts_at: '2026-10-06T19:00', ends_at: '2026-10-06T20:30',
                                            participants: 4, repeat: 'weekly' } }
      end
      assert_equal '19:00', session.reload.starts_at.strftime('%H:%M')
      assert_equal 4, session.participants
    end

    test '#destroy, an admin deletes a session, a plain member cannot' do
      sign_in users(:boris)

      assert_no_difference 'TrainingSession.count' do
        delete team_season_training_session_path(@team, @season, training_sessions(:winter_first))
      end

      sign_in users(:carla)

      assert_difference 'TrainingSession.count', -1 do
        delete team_season_training_session_path(@team, @season, training_sessions(:winter_first))
      end
    end

    test '#new, an admin sees the form and a plain member is turned away' do
      sign_in users(:carla)
      get new_team_season_training_session_path(@team, @season)

      assert_response :success

      sign_in users(:boris)
      get new_team_season_training_session_path(@team, @season)

      assert_redirected_to root_path
    end

    test '#update, rejects a session without participants' do
      sign_in users(:carla)
      session = training_sessions(:winter_first)
      patch team_season_training_session_path(@team, @season, session),
            params: { training_session: { participants: '' } }

      assert_response :unprocessable_content
      assert_equal 6, session.reload.participants
    end
  end
end
