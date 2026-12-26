# frozen_string_literal: true

class AddSpreadOverSeasonRule < ActiveRecord::Migration[8.1]
  def up
    load Rails.root.join('db/seeds/optimization_rules.rb')
    rule = OptimizationRule.find_by!(name_id: 'spreadOverSeason')
    Team.find_each do |team|
      rules = team.team_optimization_rules
      rules.create!(optimization_rule: rule) unless rules.exists?(optimization_rule: rule)
    end
  end

  def down; end
end
