# frozen_string_literal: true

class TeamPolicy < ApplicationPolicy
  def show?
    record.viewer?(user)
  end

  def create?
    true
  end

  def update?
    record.admin?(user)
  end

  class Scope < Scope
    def resolve
      scope.for_user(user)
    end
  end
end
