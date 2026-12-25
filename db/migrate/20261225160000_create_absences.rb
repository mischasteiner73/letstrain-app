# frozen_string_literal: true

class CreateAbsences < ActiveRecord::Migration[8.1]
  def change
    create_table :absences do |t|
      t.references :team_member, null: false, foreign_key: true
      t.date :starts_on, null: false
      t.date :ends_on, null: false

      t.timestamps
    end
    add_index :absences, %i[team_member_id starts_on]
  end
end
