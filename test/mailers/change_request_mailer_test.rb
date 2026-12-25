# frozen_string_literal: true

require 'test_helper'

class ChangeRequestMailerTest < ActionMailer::TestCase
  setup do
    travel_to Time.zone.local(2026, 10, 1, 12)
    seasons(:winter).state_released!
    @request = ChangeRequest.create!(requester_seat: training_seats(:winter_first_boris),
                                     counterpart: team_members(:carla_in_tennis_club))
  end

  test '#created asks the counterpart and links to the requests' do
    mail = ChangeRequestMailer.created(@request)

    assert_equal ['carla@example.com'], mail.to
    assert_includes mail.body.encoded, 'Boris Keller'
    assert_includes mail.body.encoded, '/change_requests'
  end

  test '#accepted tells the requester in their language' do
    mail = ChangeRequestMailer.accepted(@request)

    assert_equal ['boris@example.com'], mail.to
    assert_includes mail.subject, 'accepted'
  end

  test '#rejected and #obsolete tell the requester' do
    rejected = ChangeRequestMailer.rejected(@request)
    obsolete = ChangeRequestMailer.obsolete(@request)

    assert_equal ['boris@example.com'], rejected.to
    assert_equal ['boris@example.com'], obsolete.to
    assert_not_equal rejected.subject, obsolete.subject
  end
end
