# frozen_string_literal: true

class SeasonPolicy < ApplicationPolicy
  def index?
    record.team.viewer?(user)
  end

  def show?
    record.team.viewer?(user)
  end

  def create?
    record.team.admin?(user)
  end

  def update?
    record.team.admin?(user)
  end

  # Members only see the plan once it is released.
  def show_plan?
    record.team.admin_viewer?(user) || (record.team.member?(user) && record.state_released?)
  end

  def show_statistics?
    record.team.admin_viewer?(user)
  end

  def release?
    record.team.admin?(user) && record.state_locked?
  end

  def lock?
    record.team.admin?(user) && record.state_released?
  end

  def destroy?
    record.team.admin?(user)
  end
end
