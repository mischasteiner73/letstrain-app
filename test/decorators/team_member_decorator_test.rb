# frozen_string_literal: true

require 'test_helper'

class TeamMemberDecoratorTest < ActiveSupport::TestCase
  test '#display_play shows the percentage or the range' do
    member = team_members(:boris_in_tennis_club)

    assert_equal '100 %', member.decorate.display_play

    member.assign_attributes(play_mode: :range, minimum_trainings: 2, maximum_trainings: 3)

    assert_equal '2 bis 3 Trainings', member.decorate.display_play
  end

  test '#full_name joins first and last name' do
    assert_equal 'Erik Huber', team_members(:erik_invited).decorate.full_name
  end

  test '#status tells owner, joined and not joined members apart' do
    assert_equal :owner, team_members(:anna_in_tennis_club).decorate.status
    assert_equal :joined, team_members(:boris_in_tennis_club).decorate.status
    assert_equal :not_joined, team_members(:erik_invited).decorate.status
  end
end
