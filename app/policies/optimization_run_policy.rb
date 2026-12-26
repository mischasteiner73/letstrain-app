# frozen_string_literal: true

class OptimizationRunPolicy < ApplicationPolicy
  def create?
    admin?
  end

  def show?
    record.season.team.admin_viewer?(user)
  end

  # A released plan is final, so only a locked one can be generated again.
  def generation_possible?
    admin? && record.season.state_locked? && !other_run_active?
  end

  def evaluation_possible?
    admin? && !other_run_active?
  end

  private

  def admin?
    record.season.team.admin?(user)
  end

  def other_run_active?
    record.season.optimization_runs.active.exists?
  end
end
