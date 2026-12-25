# frozen_string_literal: true

class CreateTrainingSeats < ActiveRecord::Migration[8.1]
  def up
    create_table :training_seats do |t|
      t.references :training_session, null: false, foreign_key: true
      t.references :team_member, foreign_key: true
      t.timestamps
    end
    add_index :training_seats, %i[training_session_id team_member_id], unique: true

    execute <<~SQL.squish
      INSERT INTO training_seats (training_session_id, created_at, updated_at)
      SELECT training_sessions.id, NOW(), NOW()
      FROM training_sessions, generate_series(1, training_sessions.participants)
    SQL
  end

  def down
    drop_table :training_seats
  end
end
