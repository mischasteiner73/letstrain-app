# frozen_string_literal: true

class SeasonMailer < ApplicationMailer
  def announcement(season, team_member)
    prepare(season, team_member)
    send_mail('announcement')
  end

  def absence_reminder(season, team_member)
    prepare(season, team_member)
    send_mail('absence_reminder')
  end

  private

  def prepare(season, team_member)
    @season = season
    @team_member = team_member
    @absences_url = team_team_member_absences_url(season.team, team_member)
  end

  def send_mail(key)
    I18n.with_locale(@team_member.user&.locale || I18n.default_locale) do
      mail(to: @team_member.email,
           subject: t("mailers.season.#{key}.subject", team: @season.team.name, season: @season.name))
    end
  end
end
