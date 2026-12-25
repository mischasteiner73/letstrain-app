# frozen_string_literal: true

module Teams
  class TeamOptimizationRulesController < ApplicationController
    before_action :set_team
    before_action :set_team_optimization_rule, only: %i[show edit update destroy reset]

    def index
      authorize TeamOptimizationRule.new(team: @team), :index?
      @optimization_rules = OptimizationRule.ordered
      @team_optimization_rules = @team.team_optimization_rules.index_by(&:optimization_rule_id)
    end

    def show; end

    def edit; end

    # Switches a rule on for the team.
    def create
      optimization_rule = OptimizationRule.find(params.expect(:optimization_rule_id))
      rule = @team.team_optimization_rules.new(optimization_rule:)
      authorize rule
      rule.save!

      redirect_to team_team_optimization_rules_path(@team)
    end

    def update
      if @team_optimization_rule.update(team_optimization_rule_params)
        redirect_to team_team_optimization_rule_path(@team, @team_optimization_rule)
      else
        render :edit, status: :unprocessable_content
      end
    end

    # Switches a rule off for the team.
    def destroy
      @team_optimization_rule.destroy!

      redirect_to team_team_optimization_rules_path(@team)
    end

    def reset
      if @team_optimization_rule
        @team_optimization_rule.reset_to_default
        @team_optimization_rule.save!
      else
        reset_all
      end

      redirect_to team_team_optimization_rules_path(@team)
    end

    private

    def set_team
      @team = policy_scope(Team).find_by!(url_identifier: params.expect(:team_url_identifier))
    end

    def set_team_optimization_rule
      @team_optimization_rule = @team.team_optimization_rules.find_by(id: params[:id])
      return authorize(TeamOptimizationRule.new(team: @team), :reset?) if params[:id].blank?

      raise ActiveRecord::RecordNotFound if @team_optimization_rule.nil?

      authorize @team_optimization_rule
    end

    def reset_all
      TeamOptimizationRule.transaction do
        @team.team_optimization_rules.destroy_all
        TeamOptimizationRule.add_standard_rules(@team)
      end
    end

    def team_optimization_rule_params
      params.expect(team_optimization_rule: %i[weight level tolerance])
    end
  end
end
