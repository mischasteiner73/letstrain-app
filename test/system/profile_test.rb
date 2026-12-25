# frozen_string_literal: true

require 'application_system_test_case'

class ProfileTest < ApplicationSystemTestCase
  setup do
    sign_in_as :anna
    visit edit_user_registration_path
  end

  test 'changes the language without a password and the page switches' do
    select 'Englisch', from: 'Sprache'
    click_button 'Änderungen speichern'

    assert_no_selector '.qa-notice-box'
    assert_equal 'en', users(:anna).reload.locale
    assert_selector 'html[lang=en]'
    assert_selector '.qa-nav-item', text: 'Members'
  end

  test 'shows validation errors for an empty name' do
    fill_in 'Vorname', with: ''
    click_button 'Änderungen speichern'

    assert_selector '.field_with_errors', text: 'muss ausgefüllt werden'
    assert_equal 'Anna', users(:anna).reload.firstname
  end

  test 'an email change without the current password is rejected' do
    fill_in 'E-Mail', with: 'neu@example.com'
    click_button 'Änderungen speichern'

    assert_equal 'anna@example.com', users(:anna).reload.email
  end
end
