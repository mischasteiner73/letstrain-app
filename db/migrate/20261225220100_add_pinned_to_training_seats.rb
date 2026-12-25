# frozen_string_literal: true

class AddPinnedToTrainingSeats < ActiveRecord::Migration[8.1]
  def change
    add_column :training_seats, :pinned, :boolean, null: false, default: false
    reversible do |direction|
      direction.up { execute 'UPDATE training_seats SET pinned = TRUE WHERE team_member_id IS NOT NULL' }
    end
  end
end
