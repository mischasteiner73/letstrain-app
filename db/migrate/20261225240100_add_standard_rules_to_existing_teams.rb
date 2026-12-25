# frozen_string_literal: true

class AddStandardRulesToExistingTeams < ActiveRecord::Migration[8.1]
  def up
    load Rails.root.join('db/seeds/optimization_rules.rb')
    Team.find_each do |team|
      TeamOptimizationRule.add_standard_rules(team) unless team.team_optimization_rules.exists?
    end
  end

  def down; end
end
