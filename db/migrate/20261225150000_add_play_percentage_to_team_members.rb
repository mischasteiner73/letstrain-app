# frozen_string_literal: true

class AddPlayPercentageToTeamMembers < ActiveRecord::Migration[8.1]
  def change
    add_column :team_members, :play_percentage, :integer, null: false, default: 100
  end
end
