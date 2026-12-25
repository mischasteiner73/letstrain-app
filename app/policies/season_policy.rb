# frozen_string_literal: true

class SeasonPolicy < ApplicationPolicy
  def index?
    record.team.member?(user)
  end

  def show?
    record.team.member?(user)
  end

  def create?
    record.team.admin?(user)
  end

  def update?
    record.team.admin?(user)
  end

  # Members only see the plan once it is released.
  def show_plan?
    record.team.admin?(user) || (record.team.member?(user) && record.state_released?)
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
