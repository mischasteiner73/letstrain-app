# frozen_string_literal: true

module Teams
  module TeamOptimizationRules
    class TableComponent < ViewComponent::Base
      def initialize(team:, optimization_rules:, team_optimization_rules:, current_user:)
        super()
        @team = team
        @optimization_rules = optimization_rules
        @team_optimization_rules = team_optimization_rules
        @current_user = current_user
      end

      private

      attr_reader :team, :optimization_rules, :team_optimization_rules, :current_user

      def policy(rule)
        Pundit.policy(current_user, rule)
      end
    end
  end
end
