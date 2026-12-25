# frozen_string_literal: true

require 'test_helper'

class TrainingSeatTest < ActiveSupport::TestCase
  setup do
    @session = training_sessions(:winter_second)
  end

  test 'a member can be assigned once per session' do
    anna = team_members(:anna_in_tennis_club)
    @session.training_seats.first.update!(team_member: anna)
    duplicate = @session.training_seats.second
    duplicate.team_member = anna

    assert_not duplicate.valid?
    assert_includes duplicate.errors.attribute_names, :team_member_id
  end

  test 'a member of another team cannot be assigned' do
    seat = @session.training_seats.first
    seat.team_member = team_members(:boris_in_other_team)

    assert_not seat.valid?
    assert_includes seat.errors.attribute_names, :team_member
  end

  test 'free and assigned scopes split the seats' do
    first = training_sessions(:winter_first)

    assert_equal 4, first.training_seats.free.count
    assert_equal 2, first.training_seats.assigned.count
  end

  test 'deleting a member frees their seats' do
    assert_no_difference 'TrainingSeat.count' do
      team_members(:anna_in_tennis_club).destroy!
    end
    assert_equal 5, training_sessions(:winter_first).training_seats.free.count
  end

  test '#assign_manually, pins the seat with a member and unpins it when freed' do
    seat = training_sessions(:winter_second).training_seats.first

    seat.assign_manually(team_members(:carla_in_tennis_club).id)

    assert seat.reload.pinned

    seat.assign_manually(nil)

    assert_not seat.reload.pinned
    assert_nil seat.team_member_id
  end

  test '#free? is true without a member' do
    assert_predicate training_seats(:winter_first_free_a), :free?
    assert_not training_seats(:winter_first_boris).free?
  end
end
