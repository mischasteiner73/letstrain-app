# frozen_string_literal: true

module Optimizations
  # Stores the violations of the optimizer result.
  class ViolationRecorder
    def initialize(run, violations)
      @run = run
      @violations = violations
    end

    def record
      violations.each do |violation|
        run.constraint_violations.create!(
          constraint_name: violation['constraintName'], level: violation['level'], score: violation['score'].to_i,
          team_member_id: violation['personId'], training_session_id: violation['trainingSessionId'],
          training_seat_id: violation['trainingSeatId'], details: violation['details'] || {}
        )
      end
    end

    private

    attr_reader :run, :violations
  end
end
