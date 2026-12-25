# frozen_string_literal: true

class ChangeRequestPolicy < ApplicationPolicy
  def new?
    record.requester_seat&.team_member&.user == user
  end

  def create?
    new?
  end

  def accept?
    record.state_created? && record.counterpart.user == user
  end

  def reject?
    accept?
  end

  def withdraw?
    return false unless record.state_created? && record.counterpart.user != user

    record.requester.user == user || record.team.admin?(user)
  end
end
