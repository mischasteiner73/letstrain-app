# frozen_string_literal: true

# Notifications for the operator of the app, always in the default language.
class AdminMailer < ApplicationMailer
  RECIPIENT = 'mischa@pia-planer.ch'

  def team_created(team)
    @team = team

    I18n.with_locale(I18n.default_locale) do
      mail(to: RECIPIENT, subject: t('mailers.admin.team_created.subject', team: team.name))
    end
  end
end
