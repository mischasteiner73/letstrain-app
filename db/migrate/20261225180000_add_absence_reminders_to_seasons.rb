# frozen_string_literal: true

class AddAbsenceRemindersToSeasons < ActiveRecord::Migration[8.1]
  def change
    change_table :seasons, bulk: true do |t|
      t.boolean :send_absence_reminder_mails, null: false, default: false
      t.datetime :absence_reminder_sent_at
    end
  end
end
