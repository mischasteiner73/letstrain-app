# frozen_string_literal: true

class AbsencePolicy < ApplicationPolicy
  def index?
    record.team_member.team.member?(user)
  end

  def new?
    record.team_member.team.admin?(user) || (record.team_member.user == user)
  end

  def create?
    new?
  end

  def update?
    new?
  end

  def destroy?
    record.team_member.team.admin?(user) || (record.team_member.user == user && !record.locked?)
  end
end
