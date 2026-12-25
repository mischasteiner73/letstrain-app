# frozen_string_literal: true

require 'test_helper'

class TrainingSeatPolicyTest < ActiveSupport::TestCase
  test 'only admins of the team change a seat' do
    seat = training_seats(:winter_first_free_a)

    assert_predicate TrainingSeatPolicy.new(users(:carla), seat), :update?
    assert_not TrainingSeatPolicy.new(users(:boris), seat).update?
    assert_not TrainingSeatPolicy.new(users(:dora), seat).update?
  end
end
