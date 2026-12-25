# frozen_string_literal: true

require 'test_helper'

class TeamMemberTest < ActiveSupport::TestCase
  test 'normalizes the email and generates a token' do
    member = teams(:tennis_club).team_members.create!(firstname: 'Fred', lastname: 'Ott', email: ' Fred@Example.COM ')

    assert_equal 'fred@example.com', member.email
    assert_predicate member.token, :present?
  end

  test 'defaults to the user role and the owner member of a new team is an admin' do
    assert_predicate teams(:tennis_club).team_members.new, :role_user?
    assert_predicate Team.create!(name: 'New', user: users(:dora)).team_members.first, :role_admin?
  end

  test 'the email is unique within a team but not across teams' do
    duplicate = teams(:tennis_club).team_members.new(firstname: 'E', lastname: 'H', email: 'erik@example.com')

    assert_not duplicate.valid?
    assert_predicate teams(:other_team).team_members.new(firstname: 'E', lastname: 'H', email: 'erik@example.com'),
                     :valid?
  end

  test 'a user can only be one member of a team' do
    duplicate = teams(:tennis_club).team_members.new(
      firstname: 'A', lastname: 'M', email: 'a2@example.com', user: users(:anna)
    )

    assert_not duplicate.valid?
  end

  test '#accept_invitation! connects the user and invalidates the token' do
    member = team_members(:erik_invited)

    member.accept_invitation!(users(:dora))

    assert_equal users(:dora), member.reload.user
    assert_not_equal 'token-erik', member.token
    assert_not_predicate member, :invitable?
  end

  test 'the role of the owner cannot be changed' do
    owner = team_members(:anna_in_tennis_club)

    assert_not owner.update(role: :user)
    assert_includes owner.errors.details[:role].pluck(:error), :owner_unchangeable
    assert_predicate owner.reload, :role_admin?
    assert team_members(:erik_invited).update(role: :admin)
  end

  test 'the play percentage defaults to 100 and must be between 0 and 100' do
    member = teams(:tennis_club).team_members.new(firstname: 'Fred', lastname: 'Ott', email: 'fred@example.com')

    assert_equal 100, member.play_percentage
    assert_predicate member, :valid?

    [-1, 101, 50.5].each do |value|
      member.play_percentage = value

      assert_not member.valid?, "#{value} should be invalid"
    end

    [0, 50].each do |value|
      member.play_percentage = value

      assert_predicate member, :valid?
    end
  end

  test 'the range mode needs a minimum and a maximum that is not below the minimum' do
    member = teams(:tennis_club).team_members.new(firstname: 'Fred', lastname: 'Ott', email: 'fred@example.com',
                                                  play_mode: :range)

    assert_not member.valid?
    assert_equal %i[minimum_trainings maximum_trainings], member.errors.attribute_names

    member.assign_attributes(minimum_trainings: 5, maximum_trainings: 4)

    assert_not member.valid?
    assert_equal ['darf nicht kleiner als die Mindestanzahl sein'], member.errors[:maximum_trainings]

    member.maximum_trainings = 5

    assert_predicate member, :valid?
  end

  test 'the minimum and maximum are cleared again in the percentage mode' do
    member = team_members(:boris_in_tennis_club)
    member.update!(play_mode: :range, minimum_trainings: 2, maximum_trainings: 3)
    member.update!(play_mode: :percentage)

    assert_nil member.reload.minimum_trainings
    assert_nil member.maximum_trainings
  end

  test '#owner? is true only for the member of the team owner' do
    assert_predicate team_members(:anna_in_tennis_club), :owner?
    assert_not team_members(:boris_in_tennis_club).owner?
    assert_not team_members(:erik_invited).owner?
  end

  test '#upcoming_training_sessions lists only the coming trainings with a seat of the member, soonest first' do
    boris = team_members(:boris_in_tennis_club)

    travel_to Time.zone.local(2026, 10, 7, 12) do
      assert_empty boris.upcoming_training_sessions
    end
    travel_to Time.zone.local(2026, 10, 1, 12) do
      assert_equal [training_sessions(:winter_first)], boris.upcoming_training_sessions.to_a
      assert_equal 1, boris.upcoming_training_sessions(1).size
    end
  end
end
