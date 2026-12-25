# frozen_string_literal: true

require 'application_system_test_case'

class TrainingSessionsTest < ApplicationSystemTestCase
  test 'the owner creates a weekly series from the season trainings tab' do
    sign_in_as :anna
    visit team_season_path(teams(:tennis_club), seasons(:winter))
    find('.qa-third-level-navigation a', text: 'Trainings').click

    assert_selector '.qa-training-session-row', count: 2

    find('.qa-desktop-action-menu .qa-new-training-session').click

    assert_selector '.qa-notice-box', text: 'Mit Wiederholung erstellte Trainings'
    fill_in 'Beginn', with: '2026-11-03T18:00'
    fill_in 'Ende', with: '2026-11-03T19:30'
    fill_in 'Teilnehmer', with: '6'
    select 'Wöchentlich', from: 'Wiederholung'
    click_button 'Speichern'

    assert_selector '.qa-training-session-row', count: 2 + 22
    assert_selector '.qa-training-session-participants', text: '6', minimum: 1
    assert_selector '.qa-third-level-navigation .qa-active', text: 'Trainings'
  end

  test 'the trainings list shows the start and the end with date and time' do
    sign_in_as :anna
    visit team_season_training_sessions_path(teams(:tennis_club), seasons(:winter))

    assert_selector '.qa-training-session-starts-at', text: '06.10.2026 18:00'
    assert_selector '.qa-training-session-ends-at', text: '06.10.2026 19:30'
  end
end

class TrainingSessionEndSuggestionTest < ApplicationSystemTestCase
  test 'picking the start fills the end one hour later, also across midnight' do
    use_javascript_driver
    sign_in_as :anna
    visit new_team_season_training_session_path(teams(:tennis_club), seasons(:winter))

    fill_in 'Beginn', with: '2026-11-03T18:00'

    assert_field 'Ende', with: '2026-11-03T19:00'

    fill_in 'Beginn', with: '2026-11-03T23:30'

    assert_field 'Ende', with: '2026-11-04T00:30'
  end
end
