# frozen_string_literal: true

# A member asks to swap a seat with another member (Tausch) or to hand it over to a member (Abgabe).
# The counterpart accepts, and the seats change at once. No admin has to approve.
class ChangeRequest < ApplicationRecord
  belongs_to :requester_seat, class_name: 'TrainingSeat'
  belongs_to :requested_seat, class_name: 'TrainingSeat', optional: true
  belongs_to :requester, class_name: 'TeamMember'
  belongs_to :counterpart, class_name: 'TeamMember'

  enum :state, {
    created: 'created',
    accepted: 'accepted',
    rejected: 'rejected',
    obsolete: 'obsolete',
    expired: 'expired'
  }, prefix: :state, default: :created

  before_validation :set_parties, on: :create

  validate :requester_owns_seat, on: :create
  validate :counterpart_owns_requested_seat, on: :create
  validate :clash_free, if: :state_created?

  after_create_commit { ChangeRequestMailer.created(self).deliver_later }

  scope :newest_first, -> { order(created_at: :desc, id: :desc) }
  scope :involving_seat, ->(seat) { where(requester_seat: seat).or(where(requested_seat: seat)) }
  scope :involving_member, lambda { |member|
    where(requester: member).or(where(counterpart: member))
  }
  scope :expirable, lambda {
    started = TrainingSeat.joins(:training_session).where(training_sessions: { starts_at: ..Time.current }).select(:id)
    state_created.where(requester_seat_id: started).or(state_created.where(requested_seat_id: started))
  }

  def swap?
    requested_seat_id.present?
  end

  def handover?
    !swap?
  end

  def team
    requester_seat.training_session.season.team
  end

  # Applies the request when it is still possible, otherwise it is obsolete.
  def accept!
    return unless state_created?

    transaction do
      if valid?
        update!(state: :accepted)
        ChangeRequests::SeatSwapper.new(self).run
      else
        update!(state: :obsolete)
      end
    end
    notify(:accepted) if state_accepted?
  end

  def reject!
    return unless state_created?

    update!(state: :rejected)
    notify(:rejected)
  end

  def withdraw!
    destroy! if state_created?
  end

  def mark_obsolete!
    return unless state_created?

    update!(state: :obsolete)
    notify(:obsolete)
  end

  def expire!
    update!(state: :expired) if state_created?
  end

  private

  def notify(event)
    ChangeRequestMailer.public_send(event, self).deliver_later
  end

  # For a swap the counterpart is the owner of the requested seat, for a handover it is chosen.
  def set_parties
    self.requester ||= requester_seat&.team_member
    self.counterpart ||= requested_seat&.team_member
  end

  def requester_owns_seat
    errors.add(:requester_seat, :not_assigned) if requester_seat && requester_seat.team_member != requester
  end

  def counterpart_owns_requested_seat
    errors.add(:requested_seat, :not_assigned) if requested_seat && requested_seat.team_member != counterpart
  end

  def clash_free
    return if requester_seat.blank? || errors.any?

    ChangeRequests::Clashes.new(self).reasons.each { |key| errors.add(:base, key) }
  end
end
