# frozen_string_literal: true

# Preview all emails at http://localhost:3000/rails/mailers/invitation_mailer
class InvitationMailerPreview < ActionMailer::Preview
  def invite
    InvitationMailer.invite(TeamMember.where(user: nil).first || TeamMember.first)
  end
end
