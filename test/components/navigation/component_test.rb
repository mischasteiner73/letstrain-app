# frozen_string_literal: true

require 'test_helper'

module Navigation
  class ComponentTest < ViewComponent::TestCase
    setup do
      @team = teams(:tennis_club)
    end

    test 'team level has no second level' do
      render_inline(Component.new(current_user: users(:anna), tree: tree('teams')))

      assert_selector '.qa-nav-item', count: 3
      assert_no_selector '.qa-second-level-navigation'
      assert_no_selector '.qa-third-level-navigation'
    end

    test 'members level shows second and third level' do
      render_inline(Component.new(current_user: users(:anna), tree: tree('teams/team_members')))

      assert_selector '.qa-second-level-navigation a', text: 'Übersicht'
      assert_selector '.qa-third-level-navigation a.lt-third-level-navigation-active', text: 'Alle'
    end

    test 'mobile menu lists all levels of the active node' do
      render_inline(Component.new(current_user: users(:anna), tree: tree('teams/team_members')))

      assert_selector '.qa-mobile-nav-item', count: 3
      assert_selector '.qa-mobile-nav-item a', text: 'Mitglieder', count: 1
    end

    test 'without a user there is no navigation' do
      render_inline(Component.new(tree: tree('teams')))

      assert_no_selector '.qa-nav-items'
      assert_no_selector '.qa-mobile-nav'
    end

    private

    def tree(controller_path)
      TreeBuilder.new(team: @team, controller_path:, current_user: users(:anna)).main_navigation_tree
    end
  end
end
