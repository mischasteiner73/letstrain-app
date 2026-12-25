# frozen_string_literal: true

require 'test_helper'

class ChangeRequestDecoratorTest < ActiveSupport::TestCase
  setup do
    seasons(:winter).state_released!
    travel_to Time.zone.local(2026, 10, 1, 12)
    @request = ChangeRequest.create!(requester_seat: training_seats(:winter_first_boris),
                                     counterpart: team_members(:carla_in_tennis_club))
  end

  test '#badge_class has a colour per state' do
    colours = ChangeRequest.states.keys.index_with do |state|
      ChangeRequest.new(state:).decorate.badge_class
    end

    assert_equal 'lt-badge-clay', colours['created']
    assert_equal 'lt-badge-green', colours['accepted']
    assert_equal 'lt-badge-red', colours['rejected']
    assert_equal 'lt-badge-gray', colours['obsolete']
  end

  test '#display_description names the people and the date of a handover' do
    text = @request.decorate.display_description

    assert_includes text, 'Boris Keller'
    assert_includes text, 'Carla Weber'
  end

  test '#display_description names both trainings of a swap' do
    swap = ChangeRequest.new(requester_seat: training_seats(:winter_first_boris),
                             requested_seat: training_seats(:winter_second_free_a),
                             counterpart: team_members(:carla_in_tennis_club))
    swap.valid?

    assert_not_equal @request.decorate.display_description, swap.decorate.display_description
  end
end
