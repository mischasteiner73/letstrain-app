# frozen_string_literal: true

class CreateConstraintViolations < ActiveRecord::Migration[8.1]
  def change
    remove_column :optimization_runs, :violations, :jsonb, null: false, default: []

    create_table :constraint_violations do |t|
      t.references :optimization_run, null: false, foreign_key: true
      t.string :constraint_name, null: false
      t.string :level, null: false
      t.integer :score, null: false, default: 0
      t.references :team_member, foreign_key: { on_delete: :nullify }
      t.references :training_session, foreign_key: { on_delete: :nullify }
      t.references :training_seat, foreign_key: { on_delete: :nullify }

      t.timestamps
    end
  end
end
