# frozen_string_literal: true

class TeamMember < ApplicationRecord
  belongs_to :team
  belongs_to :user, optional: true
  has_many :absences, dependent: :destroy
  has_many :training_seats, dependent: :nullify
  has_many :requested_change_requests, class_name: 'ChangeRequest', foreign_key: :requester_id,
                                       inverse_of: :requester, dependent: :destroy
  has_many :received_change_requests, class_name: 'ChangeRequest', foreign_key: :counterpart_id,
                                      inverse_of: :counterpart, dependent: :destroy

  enum :role, {
    user: 'user',
    admin: 'admin'
  }, prefix: :role, default: :user

  enum :play_mode, {
    percentage: 'percentage',
    range: 'range'
  }, prefix: :play_mode, default: :percentage

  has_secure_token :token

  normalizes :email, with: ->(email) { email.strip.downcase }

  before_validation :clear_unused_play_values

  validates :firstname, :lastname, presence: true
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }, uniqueness: { scope: :team_id }
  validates :play_percentage, presence: true,
                              numericality: { only_integer: true, in: 0..100, allow_nil: true }
  validates :user_id, uniqueness: { scope: :team_id }, allow_nil: true
  validates :minimum_trainings, :maximum_trainings, presence: true, if: :play_mode_range?
  validates :minimum_trainings, :maximum_trainings,
            numericality: { only_integer: true, greater_than_or_equal_to: 0, allow_nil: true }
  validate :maximum_not_below_minimum
  validate :owner_role_unchanged, on: :update

  # The trainings of the member that have not started yet.
  def upcoming_training_sessions(limit = 5)
    TrainingSession.joins(:training_seats).where(training_seats: { team_member_id: id })
                   .where(starts_at: Time.current..).chronological.limit(limit)
  end

  def owner?
    user_id.present? && team.user_id == user_id
  end

  def invitable?
    user_id.nil?
  end

  def accept_invitation!(accepting_user)
    update!(user: accepting_user)
    regenerate_token
  end

  private

  def clear_unused_play_values
    return unless play_mode_percentage?

    self.minimum_trainings = nil
    self.maximum_trainings = nil
  end

  def maximum_not_below_minimum
    return if minimum_trainings.blank? || maximum_trainings.blank? || maximum_trainings >= minimum_trainings

    errors.add(:maximum_trainings, :on_or_above_minimum)
  end

  def owner_role_unchanged
    errors.add(:role, :owner_unchangeable) if role_changed? && owner?
  end
end
