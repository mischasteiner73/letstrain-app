# frozen_string_literal: true

class CreateOptimizationRuns < ActiveRecord::Migration[8.1]
  def change
    create_table :optimization_runs do |t|
      t.references :season, null: false, foreign_key: true
      t.string :state, null: false, default: 'queued'
      t.text :input_yaml
      t.text :result_yaml
      t.text :log
      t.text :error
      t.string :score
      t.boolean :feasible, null: false, default: false
      t.jsonb :violations, null: false, default: []
      t.datetime :started_at
      t.datetime :finished_at

      t.timestamps
    end
  end
end
