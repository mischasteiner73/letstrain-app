# frozen_string_literal: true

require 'test_helper'

class UserTest < ActiveSupport::TestCase
  def build_user(**overrides)
    User.new({ email: 'new@example.com', password: 'password123', firstname: 'Neo', lastname: 'Nord' }.merge(overrides))
  end

  test 'is valid with names, email and password, and defaults to role user and locale de' do
    user = build_user

    assert_predicate user, :valid?
    assert_equal 'user', user.role
    assert_equal 'de', user.locale
  end

  test 'requires first and last name' do
    user = build_user(firstname: '', lastname: '')

    assert_not user.valid?
    assert_includes user.errors.attribute_names, :firstname
    assert_includes user.errors.attribute_names, :lastname
  end

  test 'rejects an unsupported locale' do
    assert_not build_user(locale: 'fr').valid?
  end

  test 'rejects an unknown role' do
    assert_raises(ArgumentError) { build_user(role: 'superuser') }
  end

  test 'rejects a duplicate email regardless of case' do
    assert_not build_user(email: 'ANNA@example.com').valid?
  end

  test 'requires a password of at least 9 characters' do
    assert_not build_user(password: 'short').valid?
  end
end
