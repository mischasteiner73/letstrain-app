# frozen_string_literal: true

class OptimizationJob < ApplicationJob
  def perform(optimization_run)
    Optimizations::Solve.new(optimization_run).call
  end
end
