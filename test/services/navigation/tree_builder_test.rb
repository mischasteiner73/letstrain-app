# frozen_string_literal: true

require 'test_helper'

module Navigation
  class TreeBuilderTest < ActiveSupport::TestCase
    setup do
      @team = teams(:tennis_club)
    end

    test 'is empty without a team' do
      assert_empty build(nil, 'home').children
    end

    test 'team page activates only the team node' do
      first_level = build(@team, 'teams').children

      assert_equal [true, false, false], first_level.map(&:active?)
      assert_equal "/teams/#{@team.url_identifier}", first_level.first.path_to_use
      assert_empty first_level.first.children
    end

    test 'team page with a season and a member does not activate planning or members' do
      first_level = build(@team, 'teams', team_members(:carla_in_tennis_club), seasons(:winter)).children

      assert_equal [true, false, false], first_level.map(&:active?)
    end

    test 'members page has the same entry on second and third level' do
      members = build(@team, 'teams/team_members').children.second
      path = "/teams/#{@team.url_identifier}/team_members"

      assert_predicate members, :active?
      assert_equal path, members.path_to_use
      assert_equal path, members.children.first.path_to_use
      assert_equal path, members.children.first.children.first.path_to_use
    end

    test 'a selected member gets a second level entry with a detail tab' do
      member = team_members(:erik_invited)
      members = build(@team, 'teams/team_members', member).children.second
      member_node = members.active_child

      assert_equal 'Erik Huber', member_node.label
      assert_equal 'Detail', member_node.children.first.label
      assert_equal "/teams/#{@team.url_identifier}/team_members/#{member.id}", member_node.path_to_use
      assert_equal ['Übersicht', 'Erik Huber'], members.children.map(&:label)
    end

    test 'the season list has the same entry on second and third level' do
      training = build(@team, 'teams/seasons').children.third
      path = "/teams/#{@team.url_identifier}/seasons"

      assert_predicate training, :active?
      assert_equal 'Saisons', training.children.first.label
      assert_equal path, training.children.first.children.first.path_to_use
    end

    test 'the optimization entry is left out for non admins' do
      hidden = build(@team, 'teams', user: users(:boris)).children.third.accessible_children.map(&:label)
      shown = build(@team, 'teams').children.third.accessible_children.map(&:label)

      assert_equal %w[Saisons], hidden
      assert_equal %w[Saisons Optimierung], shown
    end

    test 'the trainings and plan tabs are left out for a plain member of a locked season' do
      training = build(@team, 'teams/seasons', nil, seasons(:winter), user: users(:boris)).children.third
      labels = training.active_child.accessible_children.map(&:label)

      assert_equal %w[Detail], labels
    end

    test 'a selected season gets a second level entry with a detail tab' do
      season = seasons(:winter)
      training = build(@team, 'teams/seasons', nil, season).children.third

      assert_equal ['Saisons', 'Optimierung', 'Winter 2026/27'], training.children.map(&:label)
      assert_equal 'Detail', training.active_child.children.first.label
    end

    test 'a selected season has a trainings tab that is active in the training sessions' do
      season = seasons(:winter)
      training = build(@team, 'teams/training_sessions', nil, season).children.third
      tabs = training.active_child.children

      assert_predicate training, :active?
      assert_equal %w[Detail Trainings Saisonplan Statistik], tabs.map(&:label)
      assert_equal ['Trainings'], tabs.select(&:active?).map(&:label)
      assert_equal "/teams/#{@team.url_identifier}/seasons/#{season.id}/training_sessions", tabs.second.path_to_use
    end

    test 'a selected season has a plan tab that is active on the plan page' do
      season = seasons(:winter)
      tabs = build(@team, 'teams/plans', nil, season).children.third.active_child.children

      assert_equal ['Saisonplan'], tabs.select(&:active?).map(&:label)
      assert_equal "/teams/#{@team.url_identifier}/seasons/#{season.id}/plan", tabs.third.path_to_use
    end

    test 'a selected member has an absences tab that is active in the absences' do
      member = team_members(:boris_in_tennis_club)
      members = build(@team, 'teams/absences', member).children.second
      tabs = members.active_child.children

      assert_predicate members, :active?
      assert_equal ['Detail', 'Sperrdaten', 'Meine Trainings', 'Anfragen'], tabs.map(&:label)
      assert_equal ['Sperrdaten'], tabs.select(&:active?).map(&:label)
      assert_equal "/teams/#{@team.url_identifier}/team_members/#{member.id}/absences", tabs.second.path_to_use
    end

    test 'the requests tab is only for the member themselves and admins' do
      carla = team_members(:carla_in_tennis_club)
      labels = lambda do |user|
        build(@team, 'teams/team_members', carla, user:).children.second.active_child.accessible_children.map(&:label)
      end

      assert_not_includes labels.call(users(:boris)), 'Anfragen'
      assert_includes labels.call(users(:carla)), 'Anfragen'
      assert_includes labels.call(users(:anna)), 'Anfragen'
    end

    private

    def build(team, controller_path, team_member = nil, season = nil, user: users(:anna))
      TreeBuilder.new(team:, team_member:, season:, controller_path:, current_user: user).main_navigation_tree
    end
  end
end
