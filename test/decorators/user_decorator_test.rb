# frozen_string_literal: true

require 'test_helper'

class UserDecoratorTest < ActiveSupport::TestCase
  test '#full_name joins first and last name' do
    assert_equal 'Anna Meier', users(:anna).decorate.full_name
  end
end
