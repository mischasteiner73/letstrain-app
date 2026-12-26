# frozen_string_literal: true

class TrainingSessionPolicy < ApplicationPolicy
  def index?
    record.season.team.admin_viewer?(user)
  end

  def create?
    record.season.team.admin?(user)
  end

  def update?
    record.season.team.admin?(user)
  end

  def destroy?
    record.season.team.admin?(user)
  end

  # Members only see the trainings of released seasons, admins see all of their teams.
  class Scope < Scope
    def resolve
      return scope.all if user.role_admin?

      scope.where(season_id: Season.state_released.or(Season.where(team_id: admin_team_ids)).select(:id))
    end

    private

    def admin_team_ids
      Team.where(user:).or(Team.where(id: TeamMember.role_admin.where(user:).select(:team_id))).select(:id)
    end
  end
end
