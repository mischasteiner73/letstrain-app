# frozen_string_literal: true

require 'test_helper'

class InvitationMailerTest < ActionMailer::TestCase
  test '#invite' do
    team_member = team_members(:erik_invited)
    mail = InvitationMailer.invite(team_member)

    assert_emails 1 do
      mail.deliver_now
    end

    assert_equal ['erik@example.com'], mail.to
    assert_equal 'Einladung zum Team Tennis Club', mail.subject
    assert_includes mail.body.encoded, '/invitations/token-erik/accept'
    assert_includes mail.body.encoded, 'invitation_token=token-erik'
  end
end
