# frozen_string_literal: true

class CreateChangeRequests < ActiveRecord::Migration[8.1]
  def change
    create_table :change_requests do |t|
      t.references :requester_seat, null: false, foreign_key: { to_table: :training_seats }
      t.references :requested_seat, foreign_key: { to_table: :training_seats }
      t.references :requester, null: false, foreign_key: { to_table: :team_members }
      t.references :counterpart, null: false, foreign_key: { to_table: :team_members }
      t.string :state, null: false, default: 'created'

      t.timestamps
    end
  end
end
