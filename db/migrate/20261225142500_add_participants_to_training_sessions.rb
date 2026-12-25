# frozen_string_literal: true

class AddParticipantsToTrainingSessions < ActiveRecord::Migration[8.1]
  def change
    change_table :training_sessions, bulk: true do |t|
      t.integer :participants, null: false, default: 6
    end
    change_column_default :training_sessions, :participants, from: 6, to: nil
  end
end
