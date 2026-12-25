# frozen_string_literal: true

# Preview all emails at http://localhost:3000/rails/mailers/change_request_mailer
class ChangeRequestMailerPreview < ActionMailer::Preview
  def created_swap
    ChangeRequestMailer.created(swap_request)
  end

  def created_handover
    ChangeRequestMailer.created(handover_request)
  end

  def accepted
    ChangeRequestMailer.accepted(handover_request)
  end

  def rejected
    ChangeRequestMailer.rejected(handover_request)
  end

  def obsolete
    ChangeRequestMailer.obsolete(handover_request)
  end

  private

  def assigned_seats
    TrainingSeat.where.not(team_member_id: nil).order(:id).limit(2).to_a
  end

  def handover_request
    seat = assigned_seats.first
    ChangeRequest.new(requester_seat: seat, requester: seat.team_member, counterpart: other_member(seat))
  end

  def swap_request
    seat, other = assigned_seats
    ChangeRequest.new(requester_seat: seat, requested_seat: other, requester: seat.team_member,
                      counterpart: other.team_member)
  end

  def other_member(seat)
    seat.team_member.team.team_members.where.not(id: seat.team_member_id).first
  end
end
