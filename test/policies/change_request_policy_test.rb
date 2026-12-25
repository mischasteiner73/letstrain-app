# frozen_string_literal: true

require 'test_helper'

class ChangeRequestPolicyTest < ActiveSupport::TestCase
  setup do
    travel_to Time.zone.local(2026, 10, 1, 12)
    seasons(:winter).state_released!
    @request = ChangeRequest.create!(requester_seat: training_seats(:winter_first_boris),
                                     counterpart: team_members(:carla_in_tennis_club))
  end

  test 'only the owner of the seat may ask' do
    assert_predicate ChangeRequestPolicy.new(users(:boris), @request), :create?
    assert_not ChangeRequestPolicy.new(users(:carla), @request).create?
  end

  test 'only the counterpart answers an open request' do
    assert_predicate ChangeRequestPolicy.new(users(:carla), @request), :accept?
    assert_not ChangeRequestPolicy.new(users(:boris), @request).accept?
    assert_not ChangeRequestPolicy.new(users(:anna), @request).reject?
  end

  test 'the counterpart cannot withdraw, even as an admin' do
    assert_not ChangeRequestPolicy.new(users(:carla), @request).withdraw?
    assert_predicate ChangeRequestPolicy.new(users(:carla), @request), :accept?
  end

  test 'the requester and admins withdraw, and nothing is left to do once it is answered' do
    assert_predicate ChangeRequestPolicy.new(users(:boris), @request), :withdraw?
    assert_predicate ChangeRequestPolicy.new(users(:anna), @request), :withdraw?
    assert_not ChangeRequestPolicy.new(users(:dora), @request).withdraw?

    @request.reject!

    assert_not ChangeRequestPolicy.new(users(:carla), @request).accept?
    assert_not ChangeRequestPolicy.new(users(:boris), @request).withdraw?
  end
end
