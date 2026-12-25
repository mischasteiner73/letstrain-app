# frozen_string_literal: true

require 'test_helper'

class AbsenceReminderJobTest < ActiveJob::TestCase
  setup do
    @season = seasons(:winter)
    @members = @season.team.team_members.count
  end

  test 'mails every member once when the deadline is a week away' do
    @season.update!(send_absence_reminder_mails: true, absence_deadline: Date.current + 7.days,
                    absence_reminder_sent_at: nil)

    assert_enqueued_jobs @members, only: ActionMailer::MailDeliveryJob do
      AbsenceReminderJob.perform_now
    end
    assert_not_nil @season.reload.absence_reminder_sent_at

    assert_no_enqueued_jobs only: ActionMailer::MailDeliveryJob do
      AbsenceReminderJob.perform_now
    end
  end

  test 'skips seasons that are too far away, switched off or past the deadline' do
    @season.update!(send_absence_reminder_mails: true, absence_deadline: Date.current + 8.days)
    seasons(:other_season).update!(send_absence_reminder_mails: false, absence_deadline: Date.current + 3.days)

    assert_no_enqueued_jobs only: ActionMailer::MailDeliveryJob do
      AbsenceReminderJob.perform_now
    end

    @season.update!(absence_deadline: Date.current - 1.day)

    assert_no_enqueued_jobs only: ActionMailer::MailDeliveryJob do
      AbsenceReminderJob.perform_now
    end
  end
end
