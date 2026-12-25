# frozen_string_literal: true

require 'test_helper'

class SeasonMailerTest < ActionMailer::TestCase
  test '#announcement names the season and the absence deadline' do
    mail = SeasonMailer.announcement(seasons(:winter), team_members(:anna_in_tennis_club))

    assert_equal ['anna@example.com'], mail.to
    assert_includes mail.subject, 'Winter 2026/27'
    assert_includes mail.body.encoded, '15.09.2026'
    assert_includes mail.body.encoded, '/absences'
  end

  test '#absence_reminder names the absence deadline' do
    german = SeasonMailer.absence_reminder(seasons(:winter), team_members(:anna_in_tennis_club))
    english = SeasonMailer.absence_reminder(seasons(:winter), team_members(:boris_in_tennis_club))

    assert_includes german.subject, 'Erinnerung'
    assert_includes german.body.encoded, '15.09.2026'
    assert_includes english.subject, 'Reminder'
    assert_includes english.body.encoded, '15.09.2026'
  end
end
