# frozen_string_literal: true

class Absence < ApplicationRecord
  belongs_to :team_member

  validates :starts_on, :ends_on, presence: true
  validate :ends_on_not_before_starts_on
  validate :not_in_locked_dates, unless: :skip_lock

  # Admins may change absences in locked dates.
  attr_accessor :skip_lock

  scope :chronological, -> { order(:starts_on, :ends_on) }

  # members can no longer change absences that touch a season whose absence deadline has passed
  def locked?
    locked_between?(starts_on, ends_on)
  end

  private

  def locked_between?(from, to)
    return false if from.blank? || to.blank?

    team_member.team.seasons.absence_deadline_passed.overlapping(from, to).exists?
  end

  # Moving an absence out of locked dates is as forbidden as moving one into them.
  def not_in_locked_dates
    before_locked = persisted? && locked_between?(starts_on_was, ends_on_was)
    errors.add(:starts_on, :locked) if locked? || before_locked
  end

  def ends_on_not_before_starts_on
    return if starts_on.blank? || ends_on.blank? || ends_on >= starts_on

    errors.add(:ends_on, :on_or_after)
  end
end
