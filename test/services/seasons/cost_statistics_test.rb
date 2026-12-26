# frozen_string_literal: true

require 'test_helper'

module Seasons
  class CostStatisticsTest < ActiveSupport::TestCase
    setup do
      @anna = team_members(:anna_in_tennis_club)
      @boris = team_members(:boris_in_tennis_club)
      @carla = team_members(:carla_in_tennis_club)
      # winter_first has anna and boris, anna and carla share the second session
      training_sessions(:winter_first).update!(price: 30)
      training_sessions(:winter_second).update!(price: 20)
      training_seats(:winter_second_free_a).update!(team_member: @anna)
      training_seats(:winter_second_free_b).update!(team_member: @carla)
      @costs = CostStatistics.new(seasons(:winter))
    end

    test '#cost, shares the price of a training between the occupied seats' do
      assert_equal 25, @costs.cost(@anna)
      assert_equal 15, @costs.cost(@boris)
      assert_equal 10, @costs.cost(@carla)
    end

    test '#total, adds up the costs of all members' do
      assert_equal 50, @costs.total
    end

    test '#cost, is 0 for a member without a seat' do
      assert_equal 0, @costs.cost(team_members(:erik_invited))
    end
  end
end
