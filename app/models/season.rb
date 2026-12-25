# frozen_string_literal: true

class Season < ApplicationRecord
  belongs_to :team
  has_many :training_sessions, dependent: :destroy
  has_many :training_seats, through: :training_sessions
  has_many :optimization_runs, dependent: :destroy

  # A released plan is final: it can not be generated again until the season is locked.
  enum :state, { locked: 'locked', released: 'released' }, default: :locked, prefix: :state

  validates :name, :starts_on, :ends_on, :absence_deadline, presence: true
  validate :ends_on_not_before_starts_on
  validate :no_overlap_with_other_seasons

  before_create :skip_reminder_when_deadline_is_near

  scope :absence_reminder_due, lambda {
    where(send_absence_reminder_mails: true, absence_reminder_sent_at: nil)
      .where(absence_deadline: Date.current..(Date.current + 7.days))
  }
  scope :absence_deadline_passed, -> { where(absence_deadline: ...Date.current) }
  scope :overlapping, ->(from, to) { where(starts_on: ..to, ends_on: from..) }

  # Seats, trainings or absences of the members changed after the given time.
  def changed_since?(time)
    training_sessions.exists?(updated_at: time..) ||
      training_seats.exists?(updated_at: time..) ||
      Absence.exists?(team_member: team.team_members, updated_at: time..)
  end

  private

  # The announcement already names a deadline that is less than a week away.
  def skip_reminder_when_deadline_is_near
    return unless absence_deadline.present? && absence_deadline <= Date.current + 7.days

    self.absence_reminder_sent_at = Time.current
  end

  def ends_on_not_before_starts_on
    return if starts_on.blank? || ends_on.blank? || ends_on >= starts_on

    errors.add(:ends_on, :on_or_after)
  end

  def no_overlap_with_other_seasons
    return if team.blank? || !dates_present_and_ordered?

    overlapping = team.seasons.where.not(id:).find_by('starts_on <= ? AND ends_on >= ?', ends_on, starts_on)
    errors.add(:starts_on, :overlaps, name: overlapping.name) if overlapping
  end

  def dates_present_and_ordered?
    starts_on.present? && ends_on.present? && ends_on >= starts_on
  end
end
