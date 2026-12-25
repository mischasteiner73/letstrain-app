# frozen_string_literal: true

class AddAbsenceDeadlineToSeasons < ActiveRecord::Migration[8.1]
  def up
    add_column :seasons, :absence_deadline, :date
    execute 'UPDATE seasons SET absence_deadline = starts_on'
    change_column_null :seasons, :absence_deadline, false
  end

  def down
    remove_column :seasons, :absence_deadline
  end
end
