# frozen_string_literal: true

require 'application_system_test_case'

class LandingPageTest < ApplicationSystemTestCase
  test 'a visitor reads what the app is for and goes to the registration' do
    visit root_path

    assert_selector 'h1', text: 'Vollautomatische Trainingsplanung'
    assert_selector '.qa-landing-free', text: 'Komplett kostenlos'
    assert_selector '.qa-landing-feature', count: 5
    assert_selector '.qa-landing-step', count: 5
    first('.qa-landing-register').click

    assert_current_path new_user_registration_path
  end

  test 'a visitor goes to the login and reads the legal pages' do
    visit root_path
    first('.qa-landing-login').click

    assert_current_path new_user_session_path

    visit root_path
    find('.qa-imprint-link').click

    assert_selector 'h1', text: 'Impressum'
    find('.qa-privacy-link').click

    assert_selector 'h1', text: 'Datenschutz'
  end

  test 'the visitor switches the landing page to English' do
    visit root_path
    find('.qa-locale-en').click

    assert_selector 'h1', text: 'Fully automatic training scheduling'
  end
end
