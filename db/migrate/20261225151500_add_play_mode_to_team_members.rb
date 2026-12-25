# frozen_string_literal: true

class AddPlayModeToTeamMembers < ActiveRecord::Migration[8.1]
  def change
    change_table :team_members, bulk: true do |t|
      t.string :play_mode, null: false, default: 'percentage'
      t.integer :minimum_trainings
      t.integer :maximum_trainings
    end
  end
end
