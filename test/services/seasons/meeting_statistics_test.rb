# frozen_string_literal: true

require 'test_helper'

module Seasons
  class MeetingStatisticsTest < ActiveSupport::TestCase
    setup do
      @season = seasons(:winter)
      @anna = team_members(:anna_in_tennis_club)
      @boris = team_members(:boris_in_tennis_club)
      @carla = team_members(:carla_in_tennis_club)
      # winter_first already has anna and boris, anna and carla meet in the second session
      training_seats(:winter_second_free_a).update!(team_member: @anna)
      training_seats(:winter_second_free_b).update!(team_member: @carla)
      @statistics = MeetingStatistics.new(@season)
    end

    test '#meetings, counts the trainings two members share in either direction' do
      assert_equal 1, @statistics.meetings(@anna, @boris)
      assert_equal 1, @statistics.meetings(@boris, @anna)
      assert_equal 1, @statistics.meetings(@anna, @carla)
      assert_equal 0, @statistics.meetings(@boris, @carla)
    end

    test '#sessions_played and #never_met_with, count per member' do
      assert_equal 2, @statistics.sessions_played(@anna)
      assert_equal 1, @statistics.sessions_played(@boris)
      assert_equal [@carla], @statistics.never_met_with(@boris)
    end

    test '#summary, aggregates over all pairs of assigned members' do
      summary = @statistics.summary

      assert_equal 1, summary.never_met
      assert_equal 0, summary.minimum
      assert_equal 1, summary.maximum
      assert_in_delta 0.7, summary.average
    end

    test '#members, leaves out members without a seat' do
      assert_equal [@anna, @boris, @carla].map(&:id).sort, @statistics.members.map(&:id).sort
    end
  end
end
