# frozen_string_literal: true

class AddKindToOptimizationRuns < ActiveRecord::Migration[8.1]
  def change
    add_column :optimization_runs, :kind, :string, null: false, default: 'solve'
  end
end
