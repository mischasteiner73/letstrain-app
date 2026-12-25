# frozen_string_literal: true

class SeasonAnnouncementJob < ApplicationJob
  def perform(season)
    season.team.team_members.find_each do |team_member|
      SeasonMailer.announcement(season, team_member).deliver_later
    end
  end
end
