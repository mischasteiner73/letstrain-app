# frozen_string_literal: true

require 'test_helper'
require 'capybara/rails'

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  include Devise::Test::IntegrationHelpers

  Capybara.register_driver :letstrain_playwright do |app|
    Capybara::Playwright::Driver.new(
      app,
      browser_type: :chromium,
      channel: :chrome,
      headless: ENV['DEBUG'].blank?,
      viewport: { width: 1280, height: 800 },
      timeout: 30_000
    )
  end

  driven_by(:rack_test)

  Capybara.default_max_wait_time = 10
  Capybara.javascript_driver = :letstrain_playwright

  setup do
    sign_out(:user)
  end

  def sign_in_as(fixture_key)
    sign_in(users(fixture_key))
    visit '/'
  end

  def use_javascript_driver
    Capybara.current_driver = Capybara.javascript_driver
  end

  def log_in_through_the_form(email, password)
    visit new_user_session_path
    fill_in 'E-Mail', with: email
    fill_in 'Passwort', with: password
    click_button 'Anmelden'
  end
end
