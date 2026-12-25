# frozen_string_literal: true

module Teams
  module Seasons
    class TableComponent < ViewComponent::Base
      def initialize(team:, seasons:, current_user:)
        super()
        @team = team
        @seasons = seasons
        @current_user = current_user
      end

      private

      attr_reader :team, :seasons, :current_user

      def policy(season)
        Pundit.policy(current_user, season)
      end
    end
  end
end
