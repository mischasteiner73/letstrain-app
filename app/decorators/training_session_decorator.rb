# frozen_string_literal: true

class TrainingSessionDecorator < ApplicationDecorator
  DATE_TIME = '%d.%m.%Y %H:%M'

  def display_starts_at
    I18n.l(starts_at, format: DATE_TIME)
  end

  def display_ends_at
    I18n.l(ends_at, format: DATE_TIME)
  end
end
