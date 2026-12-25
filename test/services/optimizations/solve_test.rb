# frozen_string_literal: true

require 'test_helper'

module Optimizations
  class SolveTest < ActiveSupport::TestCase
    FakeRunner = Struct.new(:result) do
      def solve(_input)
        result
      end

      alias_method :evaluate, :solve
    end

    setup do
      @season = seasons(:winter)
      @seat = training_sessions(:winter_second).training_seats.order(:id).first
      @run = OptimizationRun.create!(season: @season)
    end

    test '#call, applies a successful result and keeps its score and violations' do
      schedule = { 'score' => '0hard/-1medium/0soft', 'feasible' => true,
                   'constraintViolations' => [{ 'constraintName' => 'seatNotFilled', 'level' => 'medium',
                                                'score' => 1 }],
                   'trainingSeats' => [{ 'id' => @seat.id, 'personId' => team_members(:carla_in_tennis_club).id }] }
      result = LocalRunner::Result.new(success: true, schedule_yaml: YAML.dump(schedule), log: 'ok')

      Solve.new(@run, runner: FakeRunner.new(result)).call

      assert_predicate @run.reload, :finished?
      assert_equal team_members(:carla_in_tennis_club).id, @seat.reload.team_member_id
      assert_equal ['0hard/-1medium/0soft', true], [@run.score, @run.feasible]
      assert_equal [['seatNotFilled', 'medium', 1]],
                   @run.constraint_violations.pluck(:constraint_name, :level, :score)
    end

    test '#call, an evaluate run keeps the violations but leaves the seats' do
      schedule = { 'score' => '-1hard/0medium/0soft', 'feasible' => false,
                   'constraintViolations' => [{ 'constraintName' => 'personUnavailable', 'level' => 'hard',
                                                'score' => 1 }],
                   'trainingSeats' => [{ 'id' => @seat.id, 'personId' => team_members(:carla_in_tennis_club).id }] }
      result = LocalRunner::Result.new(success: true, schedule_yaml: YAML.dump(schedule), log: 'ok')
      @run.finished!
      run = OptimizationRun.create!(season: @season, kind: :evaluate)

      Solve.new(run, runner: FakeRunner.new(result)).call

      assert_nil @seat.reload.team_member_id
      assert_equal ['finished', 1], [run.reload.state, run.constraint_violations.count]
    end

    test '#call, marks the run failed and leaves the seats when the optimizer fails' do
      result = LocalRunner::Result.new(success: false, schedule_yaml: nil, log: 'invalid input')

      Solve.new(@run, runner: FakeRunner.new(result)).call

      assert_predicate @run.reload, :failed?
      assert_equal 'invalid input', @run.error
      assert_nil @seat.reload.team_member_id
    end

    test '#call, marks the run failed when something raises' do
      runner = Object.new
      runner.define_singleton_method(:solve) { |_input| raise 'jar missing' }

      Solve.new(@run, runner:).call

      assert_equal ['failed', 'jar missing'], [@run.reload.state, @run.error]
    end
  end
end
