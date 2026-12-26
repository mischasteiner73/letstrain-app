# frozen_string_literal: true

require 'test_helper'

class TeamTest < ActiveSupport::TestCase
  include ActionMailer::TestHelper

  test 'creating a team adds the owner as a joined team member and generates the url identifier' do
    team = Team.create!(name: 'New Team', user: users(:dora))

    assert_predicate team.url_identifier, :present?
    assert_equal [users(:dora)], team.team_members.map(&:user)
    assert_equal 'Dora Frei', team.team_members.first.decorate.full_name
  end

  test 'creating a team notifies the operator by mail' do
    assert_enqueued_emails 1 do
      Team.create!(name: 'New Team', user: users(:dora))
    end
    assert_enqueued_email_with AdminMailer, :team_created, args: [Team.find_by!(name: 'New Team')]
  end

  test 'requires a name' do
    assert_not Team.new(user: users(:dora)).valid?
  end

  test '.for_user returns only the teams the user is a member of' do
    assert_equal [teams(:tennis_club)], Team.for_user(users(:anna))
    assert_equal [teams(:tennis_club), teams(:other_team)].to_set, Team.for_user(users(:boris)).to_set
    assert_empty Team.for_user(users(:dora))
  end

  test '#to_param is the url identifier' do
    assert_equal 'tennisclub', teams(:tennis_club).to_param
  end

  test '#current_or_upcoming_season gives the running season, then the next one, then nothing' do
    team = teams(:tennis_club)

    travel_to(Date.new(2026, 11, 1)) { assert_equal seasons(:winter), team.current_or_upcoming_season }
    travel_to(Date.new(2026, 8, 1)) { assert_equal seasons(:winter), team.current_or_upcoming_season }
    travel_to(Date.new(2027, 5, 1)) { assert_nil team.current_or_upcoming_season }
  end
end
