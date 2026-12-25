# frozen_string_literal: true

class TrainingSeatPolicy < ApplicationPolicy
  def update?
    record.training_session.season.team.admin?(user)
  end
end
