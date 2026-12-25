# frozen_string_literal: true

module Teams
  module TeamMembers
    class TableComponent < ViewComponent::Base
      def initialize(team:, team_members:, current_user:)
        super()
        @team = team
        @team_members = team_members
        @current_user = current_user
      end

      private

      attr_reader :team, :team_members, :current_user

      def policy(team_member)
        Pundit.policy(current_user, team_member)
      end
    end
  end
end
