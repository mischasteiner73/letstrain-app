# frozen_string_literal: true

require 'application_system_test_case'

class AuthenticationTest < ApplicationSystemTestCase
  test 'anonymous visitors land on the sign in page without navigation items' do
    visit teams_path

    assert_current_path new_user_session_path
    assert_selector '.qa-alert-box', text: 'Sie müssen sich anmelden oder registrieren, um fortzufahren.'
    assert_no_selector '.qa-nav-items'
    assert_selector '.qa-locale-switch'
  end

  test 'logs in with the form and sees the navigation and the user menu' do
    log_in_through_the_form('anna@example.com', 'password123')

    assert_current_path team_path(teams(:tennis_club))
    assert_no_selector '.qa-notice-box'
    assert_selector '.qa-nav-item', text: 'Mitglieder'
    assert_selector '.qa-user-menu-button'
  end

  test 'a wrong password shows the alert and stays on the sign in page' do
    log_in_through_the_form('anna@example.com', 'wrong-password')

    assert_selector '.qa-alert-box', text: 'E-Mail oder Passwort ist ungültig.'
  end

  test 'signs up a new user with names' do
    visit new_user_registration_path
    fill_in 'Vorname', with: 'Cora'
    fill_in 'Nachname', with: 'Zehnder'
    fill_in 'E-Mail', with: 'cora@example.com'
    fill_in 'Passwort', with: 'password123', match: :first
    fill_in 'Passwortbestätigung', with: 'password123'
    click_button 'Registrieren'

    assert_current_path new_team_path
    assert_selector '.qa-user-menu-button[title="Cora Zehnder"]'
  end

  test 'anonymous visitors can switch the language to english' do
    visit new_user_session_path
    find('.qa-locale-en').click

    assert_selector 'h1', text: 'Log in'
  end
end
