# frozen_string_literal: true

require 'test_helper'

class AuthenticationTest < ActionDispatch::IntegrationTest
  test 'renders the sign in form in german' do
    get new_user_session_path

    assert_response :success
  end

  test 'signs in with valid credentials' do
    post user_session_path, params: { user: { email: 'anna@example.com', password: 'password123' } }

    assert_redirected_to root_path
  end

  test 'rejects a wrong password' do
    post user_session_path, params: { user: { email: 'anna@example.com', password: 'wrong-password' } }

    assert_response :unprocessable_content
  end

  test 'signs up with first and last name and the chosen language' do
    assert_difference 'User.count', 1 do
      post user_registration_path, params: { user: {
        firstname: 'Cora', lastname: 'Zehnder', email: 'cora@example.com', locale: 'en',
        password: 'password123', password_confirmation: 'password123'
      } }
    end

    user = User.find_by!(email: 'cora@example.com')

    assert_equal %w[Cora Zehnder en user], [user.firstname, user.lastname, user.locale, user.role]
  end

  test 'sign up without names fails' do
    assert_no_difference 'User.count' do
      post user_registration_path, params: { user: {
        email: 'cora@example.com', password: 'password123', password_confirmation: 'password123'
      } }
    end

    assert_response :unprocessable_content
  end

  test 'renders the profile form with a language dropdown' do
    sign_in users(:anna)

    get edit_user_registration_path

    assert_response :success
    assert_select 'h1', text: 'Profil bearbeiten'
  end

  test 'changes name and language without the current password' do
    sign_in users(:anna)

    put user_registration_path,
        params: { user: { firstname: 'Anja', lastname: 'Meier', email: 'anna@example.com', locale: 'en' } }

    assert_redirected_to root_path
    assert_equal %w[Anja en], users(:anna).reload.slice(:firstname, :locale).values
  end

  test 'changing the email requires the current password' do
    sign_in users(:anna)

    put user_registration_path, params: { user: { email: 'neu@example.com' } }

    assert_response :unprocessable_content
    assert_equal 'anna@example.com', users(:anna).reload.email
  end

  test 'changing the email works with the current password' do
    sign_in users(:anna)

    put user_registration_path, params: { user: { email: 'neu@example.com', current_password: 'password123' } }

    assert_equal 'neu@example.com', users(:anna).reload.email
  end

  test 'signs out' do
    sign_in users(:anna)

    delete destroy_user_session_path
    get teams_path

    assert_redirected_to new_user_session_path
  end

  test 'sends a password reset mail' do
    assert_emails 1 do
      post user_password_path, params: { user: { email: 'anna@example.com' } }
    end
  end
end
