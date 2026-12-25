# frozen_string_literal: true

require 'application_system_test_case'

class SeasonsTest < ApplicationSystemTestCase
  test 'the owner releases the plan and locks it again' do
    use_javascript_driver
    sign_in_as :anna
    visit team_season_path(teams(:tennis_club), seasons(:winter))

    assert_selector '.qa-season-state', text: 'Gesperrt'
    accept_confirm { find('.qa-desktop-action-menu .qa-release-season').click }

    assert_selector '.qa-season-state', text: 'Für alle freigegeben'
    find('.qa-desktop-action-menu .qa-lock-season').click

    assert_selector '.qa-season-state', text: 'Gesperrt'
  end

  test 'the season list shows the state of every season' do
    sign_in_as :anna
    visit team_seasons_path(teams(:tennis_club))

    assert_selector '.qa-season-row .qa-season-state', text: 'Gesperrt'
  end

  test 'the owner creates a season under the training navigation' do
    sign_in_as :anna
    visit team_path(teams(:tennis_club))
    find('.qa-nav-item a', text: 'Planung').click

    assert_selector '.qa-second-level-navigation', text: 'Saisons'
    assert_selector '.qa-season-row', text: 'Winter 2026/27'

    find('.qa-desktop-action-menu .qa-new-season').click
    fill_in 'Name', with: 'Sommer 2027'
    fill_in 'Beginn', with: '01.04.2027'
    fill_in 'Ende', with: '30.09.2027'
    fill_in 'Meldeschluss Abwesenheiten', with: '15.03.2027'
    click_button 'Speichern'

    assert_selector '.qa-season-name', text: 'Sommer 2027'
    assert_selector '.qa-second-level-navigation', text: 'Sommer 2027'
    assert_selector '.qa-third-level-navigation .qa-active', text: 'Detail'
  end
end
