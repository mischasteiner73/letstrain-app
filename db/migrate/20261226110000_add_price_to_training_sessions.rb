# frozen_string_literal: true

class AddPriceToTrainingSessions < ActiveRecord::Migration[8.1]
  def change
    add_column :training_sessions, :price, :decimal, precision: 8, scale: 2, default: 0, null: false
  end
end
