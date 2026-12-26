# frozen_string_literal: true

class TeamMemberPolicy < ApplicationPolicy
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

  def show_change_requests?
    record.user == user || record.team.admin_viewer?(user)
  end

  def invite?
    record.team.admin?(user) && record.invitable?
  end

  def destroy?
    record.team.admin?(user) && !record.owner?
  end
end
