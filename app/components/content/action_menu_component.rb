# frozen_string_literal: true

module Content
  class ActionMenuComponent < ViewComponent::Base
    renders_many :actions

    def render?
      actions.any?
    end
  end
end
