# frozen_string_literal: true

class ChangeRequestMailer < ApplicationMailer
  def created(change_request)
    prepare(change_request, change_request.counterpart)
    send_mail('created')
  end

  def accepted(change_request)
    prepare(change_request, change_request.requester)
    send_mail('accepted')
  end

  def rejected(change_request)
    prepare(change_request, change_request.requester)
    send_mail('rejected')
  end

  def obsolete(change_request)
    prepare(change_request, change_request.requester)
    send_mail('obsolete')
  end

  private

  def prepare(change_request, recipient)
    @change_request = change_request
    @recipient = recipient
    @url = team_team_member_change_requests_url(change_request.team, recipient)
  end

  def send_mail(key)
    I18n.with_locale(@recipient.user&.locale || I18n.default_locale) do
      mail(to: @recipient.email, subject: t("mailers.change_request.#{key}.subject"))
    end
  end
end
