# frozen_string_literal: true

class UserDecorator < ApplicationDecorator
  def full_name
    "#{firstname} #{lastname}"
  end
end
