# frozen_string_literal: true

require 'test_helper'

module Optimizations
  class InputBuilderTest < ActiveSupport::TestCase
    setup do
      @season = seasons(:winter)
      @input = YAML.safe_load(InputBuilder.new(@season, time_limit_seconds: 7).yaml)
    end

    test '#yaml, has a seat per place and pins the seats given by hand' do
      seats = @input['trainingSeats']

      assert_equal 12, seats.size
      assert_equal(2, seats.count { |seat| seat['pinned'] })
      assert_equal [team_members(:anna_in_tennis_club).id, team_members(:boris_in_tennis_club).id].sort,
                   seats.select { |seat| seat['pinned'] }.pluck('personId').sort
    end

    test '#yaml, writes the rules of the team with weight and tolerance, and leaves out the switched off ones' do
      team_optimization_rules(:tennis_club_seats_per_person).destroy!
      team_optimization_rules(:tennis_club_play_with_everybody).update!(weight: 3, tolerance: 0)
      input = YAML.safe_load(InputBuilder.new(Season.find(@season.id)).yaml)

      assert_equal [{ 'name' => 'personUnavailable', 'level' => 'hard', 'weight' => 1 },
                    { 'name' => 'personNotDoubleBooked', 'level' => 'hard', 'weight' => 1 },
                    { 'name' => 'playWithEverybody', 'level' => 'soft', 'weight' => 3, 'tolerance' => 0 }],
                   input['constraints']
    end

    test '#yaml, writes the trainings as local times' do
      first = @input['trainingSessions'].find { |session| session['id'] == training_sessions(:winter_first).id }

      assert_equal '2026-10-06T18:00:00', first['startsAt']
    end

    test '#yaml, turns an absence into whole days' do
      holiday = @input['unavailabilities'].find { |absence| absence['id'] == absences(:boris_holiday).id }

      assert_equal({ 'startsAt' => '2026-12-20T00:00:00', 'endsAt' => '2027-01-04T00:00:00' },
                   holiday.slice('startsAt', 'endsAt'))
    end

    test '#yaml, gives members with a percentage their share and members with a range their range' do
      boris = team_members(:boris_in_tennis_club)
      boris.update!(play_mode: 'range', minimum_trainings: 1, maximum_trainings: 2)
      input = YAML.safe_load(InputBuilder.new(Season.find(@season.id)).yaml)
      persons = input['persons'].index_by { |person| person['id'] }

      assert_equal [1, 2], persons[boris.id].values_at('minimumSeats', 'maximumSeats')
      assert_equal 3, persons[team_members(:anna_in_tennis_club).id]['minimumSeats']
    end

    test '#yaml, passes the time limit' do
      assert_equal 7, @input['solver']['timeLimitSeconds']
    end
  end
end
