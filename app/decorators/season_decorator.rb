# frozen_string_literal: true

class SeasonDecorator < ApplicationDecorator
  def display_range
    "#{I18n.l(starts_on)} – #{I18n.l(ends_on)}"
  end
end
