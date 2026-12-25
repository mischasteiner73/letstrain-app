# frozen_string_literal: true

class AddStateToSeasons < ActiveRecord::Migration[8.1]
  def change
    add_column :seasons, :state, :string, null: false, default: 'locked'
  end
end
