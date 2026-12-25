# frozen_string_literal: true

class CreateOptimizationRules < ActiveRecord::Migration[8.1]
  def change
    create_table :optimization_rules do |t|
      t.string :name_id, null: false
      t.string :default_level, null: false, default: 'soft'
      t.boolean :can_change_level, null: false, default: false
      t.integer :min_weight, null: false, default: 1
      t.integer :max_weight, null: false, default: 1000
      t.integer :default_weight, null: false, default: 1
      t.integer :default_tolerance
      t.integer :order_no, null: false, default: 0

      t.timestamps
      t.index :name_id, unique: true
    end

    create_table :team_optimization_rules do |t|
      t.references :team, null: false, foreign_key: true
      t.references :optimization_rule, null: false, foreign_key: true
      t.string :level, null: false
      t.integer :weight, null: false
      t.integer :tolerance

      t.timestamps
      t.index %i[team_id optimization_rule_id], unique: true
    end
  end
end
