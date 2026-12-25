# frozen_string_literal: true

module Teams
  module TrainingSessions
    class TableComponent < ViewComponent::Base
      def initialize(team:, season:, training_sessions:, current_user:)
        super()
        @team = team
        @season = season
        @training_sessions = training_sessions
        @current_user = current_user
      end

      private

      attr_reader :team, :season, :training_sessions, :current_user

      def policy(training_session)
        Pundit.policy(current_user, training_session)
      end
    end
  end
end
