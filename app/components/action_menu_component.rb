# frozen_string_literal: true

class ActionMenuComponent < ViewComponent::Base
  renders_many :action_items

  def render?
    action_items.any?
  end
end
