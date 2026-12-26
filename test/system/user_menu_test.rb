# frozen_string_literal: true

require 'application_system_test_case'

class UserMenuTest < ApplicationSystemTestCase
  setup do
    use_javascript_driver
    sign_in_as :anna
  end

  test 'the menu is closed first and opens with name and email on click' do
    assert_no_selector '.qa-user-menu'

    find('.qa-user-menu-button').click

    assert_selector '.qa-user-menu', text: 'Anna Meier'
    assert_selector '.qa-user-menu .qa-user-email', text: 'anna@example.com'
    assert_no_selector '.qa-user-menu .qa-locale-switch'
    assert_selector '.qa-user-menu .qa-teams-link', text: 'Teams'
  end

  test 'closes on a click outside' do
    find('.qa-user-menu-button').click

    assert_selector '.qa-user-menu'

    find('.lt-content').click

    assert_no_selector '.qa-user-menu'
  end

  test 'opens the profile page from the menu' do
    find('.qa-user-menu-button').click
    find('.qa-profile-link').click

    assert_current_path edit_user_registration_path
  end

  test 'signs out from the menu' do
    find('.qa-user-menu-button').click
    find('.qa-sign-out').click

    assert_current_path root_path
    assert_selector '.qa-landing-login'
    assert_no_selector '.qa-user-menu-button'
  end
end
