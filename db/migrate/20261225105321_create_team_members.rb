# frozen_string_literal: true

class CreateTeamMembers < ActiveRecord::Migration[8.1]
  def change
    create_table :team_members do |t|
      t.references :team, null: false, foreign_key: true
      t.references :user, foreign_key: true
      t.string :firstname, null: false
      t.string :lastname, null: false
      t.string :email, null: false
      t.string :token, null: false

      t.timestamps
    end
    add_index :team_members, :token, unique: true
    add_index :team_members, %i[team_id email], unique: true
    add_index :team_members, %i[team_id user_id], unique: true
  end
end
