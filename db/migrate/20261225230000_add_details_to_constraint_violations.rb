# frozen_string_literal: true

class AddDetailsToConstraintViolations < ActiveRecord::Migration[8.1]
  def change
    add_column :constraint_violations, :details, :jsonb, null: false, default: {}
  end
end
