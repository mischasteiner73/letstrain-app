# frozen_string_literal: true

class TrainingSeat < ApplicationRecord
  belongs_to :training_session
  belongs_to :team_member, optional: true
  has_many :requested_change_requests, class_name: 'ChangeRequest', foreign_key: :requester_seat_id,
                                       inverse_of: :requester_seat, dependent: :destroy
  has_many :received_change_requests, class_name: 'ChangeRequest', foreign_key: :requested_seat_id,
                                      inverse_of: :requested_seat, dependent: :destroy

  validates :team_member_id, uniqueness: { scope: :training_session_id }, allow_nil: true
  validate :team_member_belongs_to_team

  after_update :obsolete_change_requests, if: :saved_change_to_team_member_id?

  scope :free, -> { where(team_member_id: nil) }
  scope :assigned, -> { where.not(team_member_id: nil) }

  # A seat given by hand is pinned, so the optimizer keeps it. A freed seat is open for the optimizer again.
  def assign_manually(team_member_id)
    update(team_member_id:, pinned: team_member_id.present?)
  end

  def free?
    team_member_id.nil?
  end

  private

  def obsolete_change_requests
    ChangeRequest.state_created.involving_seat(self).find_each(&:mark_obsolete!)
  end

  def team_member_belongs_to_team
    return if team_member_id.nil? || team_member&.team_id == training_session.season.team_id

    errors.add(:team_member, :invalid)
  end
end
