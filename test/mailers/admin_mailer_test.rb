# frozen_string_literal: true

require 'test_helper'

class AdminMailerTest < ActionMailer::TestCase
  test '#team_created' do
    mail = AdminMailer.team_created(teams(:tennis_club))

    assert_equal ['mischa@pia-planer.ch'], mail.to
    assert_equal 'Neues Team: Tennis Club', mail.subject
    assert_includes mail.body.encoded, 'Anna Meier'
    assert_includes mail.body.encoded, 'anna@example.com'
  end
end
