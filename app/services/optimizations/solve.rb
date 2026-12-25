# frozen_string_literal: true

module Optimizations
  # Runs one optimization run: builds the input and calls the optimizer. A solve run writes the plan into the
  # season, an evaluate run only keeps the violations of the plan as it is.
  class Solve
    def initialize(run, runner: LocalRunner.new)
      @run = run
      @runner = runner
    end

    def call
      run.update!(state: :running, started_at: Time.current, input_yaml: InputBuilder.new(run.season).yaml)
      solve
    rescue StandardError => e
      Rails.logger.error("Optimization run #{run.id} failed: #{e.message}")
      fail_with(e.message)
    end

    private

    attr_reader :run, :runner

    def solve
      result = run.kind_evaluate? ? runner.evaluate(run.input_yaml) : runner.solve(run.input_yaml)
      result.success ? finish(result) : fail_with(result.log, result)
    end

    def finish(result)
      schedule = YAML.safe_load(result.schedule_yaml)
      ResultApplier.new(run.season, schedule).apply if run.kind_solve?
      ViolationRecorder.new(run, schedule['constraintViolations'].to_a).record
      run.update!(finished_attributes(result, schedule))
    end

    def finished_attributes(result, schedule)
      { state: :finished, finished_at: Time.current, result_yaml: result.schedule_yaml, log: result.log,
        score: schedule['score'], feasible: schedule['feasible'] }
    end

    def fail_with(message, result = nil)
      run.update!(state: :failed, finished_at: Time.current, error: message, log: result&.log,
                  result_yaml: result&.schedule_yaml)
    end
  end
end
