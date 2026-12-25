# frozen_string_literal: true

require 'application_system_test_case'

class TeamsTest < ApplicationSystemTestCase
  include ActionMailer::TestHelper

  test 'a team with a blank name shows the form error and can be cancelled' do
    sign_in_as :anna
    visit edit_team_path(teams(:tennis_club))
    fill_in 'Name', with: ''
    click_button 'Speichern'

    assert_selector '.qa-form-error-notification', text: 'Deine Eingabe konnte nicht gespeichert werden.'

    find('.qa-cancel').click

    assert_current_path team_path(teams(:tennis_club))
  end

  test 'a member page shows the name on the second level and a detail tab' do
    sign_in_as :anna
    visit team_team_members_path(teams(:tennis_club))
    find('.qa-team-member-name', text: 'Erik Huber').click

    assert_selector '.qa-second-level-navigation', text: 'Erik Huber'
    assert_selector '.qa-third-level-navigation .qa-active', text: 'Detail'
    assert_selector '.qa-team-member-email', text: 'erik@example.com'
    assert_selector '.qa-team-member-status', text: 'Noch nicht beigetreten'
  end

  test 'navigation levels follow the page' do
    sign_in_as :anna
    visit team_path(teams(:tennis_club))

    assert_selector '.qa-nav-item', text: 'Dashboard'
    assert_no_selector '.qa-second-level-navigation'
    assert_no_selector '.qa-third-level-navigation'

    find('.qa-nav-item a', text: 'Mitglieder').click

    assert_selector '.qa-second-level-navigation', text: 'Übersicht'
    assert_selector '.qa-third-level-navigation .qa-active', text: 'Alle'
  end

  test 'a new user creates a team and becomes its owner' do
    sign_in_as :dora

    assert_current_path new_team_path
    fill_in 'Name', with: 'Dienstagsgruppe'
    click_button 'Speichern'

    assert_no_selector '.qa-notice-box'
    assert_selector '.qa-edit-team'

    find('.qa-nav-item a', text: 'Mitglieder').click

    assert_selector '.qa-team-member-row', count: 1
    assert_selector '.qa-owner-badge', text: 'Besitzer'
  end

  test 'the owner adds a member and invites them' do
    sign_in_as :anna
    visit team_team_members_path(teams(:tennis_club))
    find('.qa-desktop-action-menu .qa-new-team-member').click
    fill_in 'Vorname', with: 'Fred'
    fill_in 'Nachname', with: 'Ott'
    fill_in 'E-Mail', with: 'fred@example.com'
    click_button 'Speichern'

    assert_no_selector '.qa-notice-box'
    assert_selector '.qa-team-member-row', text: 'Fred Ott'

    assert_enqueued_emails 1 do
      within('.qa-team-member-row', text: 'Fred Ott') { find('.qa-desktop-action-menu .qa-invite').click }

      assert_selector '.qa-notice-box', text: 'Die Einladung wurde an fred@example.com gesendet.'
    end
  end

  test 'an invited person registers through the link and lands in the team' do
    visit new_user_registration_path(invitation_token: 'token-erik', user: { email: 'erik@example.com' })

    assert_field 'E-Mail', with: 'erik@example.com'
    fill_in 'Vorname', with: 'Erik'
    fill_in 'Nachname', with: 'Huber'
    fill_in 'Passwort', with: 'password123', match: :first
    fill_in 'Passwortbestätigung', with: 'password123'
    click_button 'Registrieren'

    assert_selector 'h1', text: 'Tennis Club'
    assert_selector '.qa-user-menu-button[title="Erik Huber"]'
  end

  test 'a member sees the team members but cannot manage them' do
    sign_in_as :boris
    visit team_team_members_path(teams(:tennis_club))

    assert_selector '.qa-team-member-row', count: 4
    assert_no_selector '.qa-new-team-member'
  end

  test 'a member cannot edit the team, the owner can' do
    sign_in_as :boris
    visit team_path(teams(:tennis_club))

    assert_no_selector '.qa-edit-team'

    sign_in_as :anna
    visit team_path(teams(:tennis_club))

    assert_selector '.qa-edit-team'
  end

  test 'the user menu leads to the list with only the teams of the user' do
    use_javascript_driver
    sign_in_as :boris
    find('.qa-user-menu-button').click
    find('.qa-teams-link').click

    assert_current_path teams_path
    assert_selector '.qa-team-row', count: 2

    sign_in_as :anna
    visit teams_path

    assert_selector '.qa-team-row', count: 1, text: 'Tennis Club'
  end
end
