# frozen_string_literal: true

require 'test_helper'

class LocalesControllerTest < ActionDispatch::IntegrationTest
  test 'anonymous visitors can switch to english and the choice is kept' do
    patch locale_path(locale: 'en')

    assert_equal 'en', session[:locale]
  end

  test 'a signed in user switch is stored on the user' do
    sign_in users(:anna)

    patch locale_path(locale: 'en')

    assert_equal 'en', users(:anna).reload.locale
  end

  test 'rejects an unsupported language' do
    patch locale_path(locale: 'fr')

    assert_response :unprocessable_content
  end
end
