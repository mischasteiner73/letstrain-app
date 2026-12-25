# frozen_string_literal: true

require 'test_helper'

class OptimizationRunPolicyTest < ActiveSupport::TestCase
  setup do
    @season = seasons(:winter)
    @run = OptimizationRun.new(season: @season)
  end

  test 'an admin may generate a locked plan, but not a released one' do
    assert_predicate OptimizationRunPolicy.new(users(:carla), @run), :generation_possible?

    @season.state_released!

    assert_not OptimizationRunPolicy.new(users(:carla), @run).generation_possible?
  end

  test 'an admin may always evaluate, a plain member never' do
    @season.state_released!

    assert_predicate OptimizationRunPolicy.new(users(:carla), @run), :evaluation_possible?
    assert_not OptimizationRunPolicy.new(users(:boris), @run).evaluation_possible?
  end

  test 'nothing is possible while a run is active' do
    @season.optimization_runs.create!

    assert_not OptimizationRunPolicy.new(users(:carla), @run).generation_possible?
    assert_not OptimizationRunPolicy.new(users(:carla), @run).evaluation_possible?
  end
end
