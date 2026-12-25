# frozen_string_literal: true

class InvitationMailer < ApplicationMailer
  def invite(team_member)
    @team_member = team_member
    @register_and_accept_invitation_url = new_user_registration_url(
      invitation_token: team_member.token, user: { email: team_member.email }
    )
    @accept_invitation_url = accept_invitation_url(id: team_member.token)

    I18n.with_locale(I18n.default_locale) do
      mail(to: team_member.email, subject: t('mailers.invitation.subject', team: team_member.team.name))
    end
  end
end
