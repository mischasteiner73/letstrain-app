# frozen_string_literal: true

class AbsenceReminderJob < ApplicationJob
  def perform
    Season.absence_reminder_due.find_each do |season|
      season.team.team_members.find_each do |team_member|
        SeasonMailer.absence_reminder(season, team_member).deliver_later
      end
      season.update_columns(absence_reminder_sent_at: Time.current) # rubocop:disable Rails/SkipsModelValidations
    end
  end
end
