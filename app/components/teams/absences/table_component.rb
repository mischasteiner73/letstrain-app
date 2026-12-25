# frozen_string_literal: true

module Teams
  module Absences
    class TableComponent < ViewComponent::Base
      def initialize(team:, team_member:, absences:, current_user:)
        super()
        @team = team
        @team_member = team_member
        @absences = absences
        @current_user = current_user
      end

      private

      attr_reader :team, :team_member, :absences, :current_user

      def policy(absence)
        Pundit.policy(current_user, absence)
      end
    end
  end
end
