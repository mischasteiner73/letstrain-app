# frozen_string_literal: true

class TeamOptimizationRulePolicy < ApplicationPolicy
  # The rules are only for admins.
  def index?
    record.team.admin_viewer?(user)
  end

  def show?
    record.team.admin_viewer?(user)
  end

  def create?
    record.team.admin?(user)
  end

  def update?
    record.team.admin?(user)
  end

  def destroy?
    record.team.admin?(user)
  end

  def reset?
    record.team.admin?(user)
  end
end
