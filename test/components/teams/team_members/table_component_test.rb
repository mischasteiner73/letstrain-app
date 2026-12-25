# frozen_string_literal: true

require 'test_helper'

module Teams
  module TeamMembers
    class TableComponentTest < ViewComponent::TestCase
      test 'renders a row for each team member with name, email and status' do
        render_inline new_component(users(:anna))

        assert_selector '.qa-team-member-row', count: 4
        assert_selector '.qa-team-member-row', text: 'Erik Huber'
        assert_selector '.qa-team-member-row', text: 'erik@example.com'
      end

      test 'shows the status of each team member' do
        render_inline new_component(users(:anna))

        assert_selector '.qa-owner-badge', count: 1
        assert_selector '.qa-joined-badge', count: 2
        assert_selector '.qa-invited-badge', count: 1
      end

      test 'the owner can edit all, invite only members who have not joined and delete all but themselves' do
        render_inline new_component(users(:anna))

        assert_selector '.qa-desktop-action-menu .qa-edit-team-member', count: 4
        assert_selector '.qa-desktop-action-menu .qa-invite', count: 1
        assert_selector '.qa-desktop-action-menu .qa-delete-team-member', count: 3
      end

      test 'every member can open the details of all team members' do
        render_inline new_component(users(:boris))

        assert_selector '.qa-desktop-action-menu .qa-show-team-member', count: 4
      end

      test 'a member without owner rights gets no actions' do
        render_inline new_component(users(:boris))

        assert_no_selector '.qa-edit-team-member'
        assert_no_selector '.qa-invite'
        assert_no_selector '.qa-delete-team-member'
      end

      private

      def new_component(user)
        Teams::TeamMembers::TableComponent.new(
          team: teams(:tennis_club),
          team_members: teams(:tennis_club).team_members.order(:firstname),
          current_user: user
        )
      end
    end
  end
end
