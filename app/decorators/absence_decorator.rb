# frozen_string_literal: true

class AbsenceDecorator < ApplicationDecorator
  def display_range
    return I18n.l(starts_on) if starts_on == ends_on

    "#{I18n.l(starts_on)} – #{I18n.l(ends_on)}"
  end
end
