# frozen_string_literal: true

# Preview all emails at http://localhost:3000/rails/mailers/season_mailer
class SeasonMailerPreview < ActionMailer::Preview
  def announcement
    SeasonMailer.announcement(Season.first, TeamMember.first)
  end

  def absence_reminder
    SeasonMailer.absence_reminder(Season.first, TeamMember.first)
  end
end
