# frozen_string_literal: true

require 'test_helper'

module Optimizations
  class LocalRunnerTest < ActiveSupport::TestCase
    setup do
      skip 'optimizer jar is not built' unless File.exist?(Rails.configuration.x.optimizer.jar_path)
    end

    test '#solve, solves the input of a season with the real optimizer' do
      input = InputBuilder.new(seasons(:winter), time_limit_seconds: 2).yaml

      result = LocalRunner.new.solve(input)
      schedule = YAML.safe_load(result.schedule_yaml)

      assert result.success
      assert_equal 12, schedule['trainingSeats'].size
      assert_includes schedule, 'score'
    end

    test '#solve, reports invalid input as a failure with the problems in the log' do
      result = LocalRunner.new.solve("persons: []\n")

      assert_not result.success
      assert_predicate result.log, :present?
    end
  end
end
