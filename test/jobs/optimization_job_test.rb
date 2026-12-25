# frozen_string_literal: true

require 'test_helper'

class OptimizationJobTest < ActiveJob::TestCase
  test 'runs the optimization of the run, a broken optimizer fails the run' do
    run = OptimizationRun.create!(season: seasons(:winter))
    optimizer = Rails.configuration.x.optimizer
    original = optimizer.jar_path
    optimizer.jar_path = '/nonexistent/optimizer.jar'

    OptimizationJob.perform_now(run)

    assert_predicate run.reload, :failed?
    assert_predicate run.input_yaml, :present?
  ensure
    optimizer.jar_path = original
  end
end
