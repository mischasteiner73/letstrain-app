# frozen_string_literal: true

require 'test_helper'

class SeasonAnnouncementJobTest < ActiveJob::TestCase
  test 'mails every member of the team' do
    season = seasons(:winter)

    assert_enqueued_jobs season.team.team_members.count, only: ActionMailer::MailDeliveryJob do
      SeasonAnnouncementJob.perform_now(season)
    end
  end
end
