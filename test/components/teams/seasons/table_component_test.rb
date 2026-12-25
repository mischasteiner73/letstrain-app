# frozen_string_literal: true

require 'test_helper'

module Teams
  module Seasons
    class TableComponentTest < ViewComponent::TestCase
      test 'renders a row with name and period for each season' do
        render_inline new_component(users(:boris))

        assert_selector '.qa-season-row', count: 1
        assert_selector '.qa-season-name', text: 'Winter 2026/27'
        assert_selector '.qa-season-range', text: '01.10.2026 – 31.03.2027'
      end

      test 'admins can edit and delete, plain members only show' do
        render_inline new_component(users(:carla))

        assert_selector '.qa-desktop-action-menu .qa-edit-season', count: 1
        assert_selector '.qa-desktop-action-menu .qa-delete-season', count: 1

        render_inline new_component(users(:boris))

        assert_selector '.qa-desktop-action-menu .qa-show-season', count: 1
        assert_no_selector '.qa-edit-season'
        assert_no_selector '.qa-delete-season'
      end

      private

      def new_component(user)
        TableComponent.new(team: teams(:tennis_club), seasons: teams(:tennis_club).seasons, current_user: user)
      end
    end
  end
end
