# frozen_string_literal: true

class AddRoleToTeamMembers < ActiveRecord::Migration[8.1]
  def up
    add_column :team_members, :role, :string, null: false, default: 'user'
    execute <<~SQL.squish
      UPDATE team_members SET role = 'admin'
      FROM teams WHERE teams.id = team_members.team_id AND teams.user_id = team_members.user_id
    SQL
  end

  def down
    remove_column :team_members, :role
  end
end
